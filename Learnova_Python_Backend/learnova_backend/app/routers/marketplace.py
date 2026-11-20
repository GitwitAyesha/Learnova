from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.core.security import current_user
from app.models import Listing, Order, User
from app.schemas import ListingIn, ListingOut, OrderOut

router = APIRouter(prefix="/api/marketplace", tags=["Marketplace"])


@router.get("/listings", response_model=list[ListingOut])
def listings(q: str | None = None, limit: int = Query(20, ge=1, le=100), db: Session = Depends(get_db)):
    stmt = select(Listing)
    if q:
        stmt = stmt.where(Listing.title.ilike(f"%{q}%"))
    return db.scalars(stmt.order_by(Listing.id.desc()).limit(limit)).all()


@router.post("/listings", response_model=ListingOut, status_code=201)
def create_listing(body: ListingIn, user: User = Depends(current_user), db: Session = Depends(get_db)):
    listing = Listing(seller_id=user.id, **body.model_dump())
    db.add(listing)
    db.commit()
    db.refresh(listing)
    return listing


@router.post("/orders/{listing_id}", response_model=OrderOut, status_code=201)
def create_order(listing_id: int, user: User = Depends(current_user), db: Session = Depends(get_db)):
    listing = db.get(Listing, listing_id)
    if listing is None:
        raise HTTPException(status_code=404, detail="Listing not found")
    if listing.seller_id == user.id:
        raise HTTPException(status_code=400, detail="Cannot order your own listing")
    order = Order(buyer_id=user.id, listing_id=listing_id, status="unpaid")
    db.add(order)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Order already exists")
    db.refresh(order)
    return order


@router.get("/orders", response_model=list[OrderOut])
def my_orders(user: User = Depends(current_user), db: Session = Depends(get_db)):
    return db.scalars(select(Order).where(Order.buyer_id == user.id).order_by(Order.id.desc())).all()
