
import json
import logging
import os

import firebase_admin
from firebase_admin import credentials, messaging
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.device_token_model import DeviceToken


logger = logging.getLogger(__name__)


def initialize_firebase():
    if firebase_admin._apps:
        return

    service_account_json = os.getenv(
        "FIREBASE_SERVICE_ACCOUNT_JSON"
    )

    if service_account_json:
        credential = credentials.Certificate(
            json.loads(service_account_json)
        )
    else:
        # Local development only:
        # GOOGLE_APPLICATION_CREDENTIALS can point
        # to a service account JSON file.
        credential = credentials.ApplicationDefault()

    firebase_admin.initialize_app(credential)


def send_push_notification(
    db: Session,
    user_id: int,
    title: str,
    body: str,
    booking_id: int,
):
    tokens = db.scalars(
        select(DeviceToken.token).where(
            DeviceToken.user_id == user_id
        )
    ).all()

    if not tokens:
        return

    try:
        initialize_firebase()
    except Exception:
        logger.exception(
            "Firebase initialization failed"
        )
        return

    for token in tokens:
        try:
            messaging.send(
                messaging.Message(
                    notification=messaging.Notification(
                        title=title,
                        body=body,
                    ),
                    data={
                        "type": "booking",
                        "booking_id": str(booking_id),
                    },
                    token=token,
                )
            )
        except Exception:
            # Push failure should not break
            # an already saved booking.
            logger.exception(
                "FCM send failed for user %s",
                user_id,
            )
