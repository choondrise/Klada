# Welcome to Cloud Functions for Firebase for Python!
# To get started, simply uncomment the below code or create your own.
# Deploy with `firebase deploy`

from firebase_functions.firestore_fn import (
    on_document_created,
    Event,
    DocumentSnapshot
)
from firebase_admin import initialize_app, credentials, firestore, messaging
import firebase_functions
import time

cred = credentials.ApplicationDefault()
initialize_app(cred)

db = firestore.client()
firebase_functions.options.set_global_options(max_instances=10)


room_mapping = {
    "room_1": "Gold 1 🏆💰", 
    "room_2": "Gold 2 🏆💰", 
    "room_3": "Gold 3 🏆💰", 
    "room_premium": "Premium 💎💰"}


@on_document_created(document="messages/{roomName}/messages/{messageId}")
def send_notification(event: Event[DocumentSnapshot | None]) -> None:
    """
    Listens for new documents added to the `/messages/{roomName}/messages/` path.
    Sends a notification to all users with active notification settings.
    """
    if event.data is None:
        print("No event data found. Exiting.")
        return

    # Extract room details from the event parameters
    room_name = event.params.get("roomName", "Unknown Room Name")
    message_id = event.params.get("messageId", "Unknown Message ID")
    isPicture = event.data.get("isPicture")
    message_content = event.data.get("message")
    if isPicture:
        message_content = "📸 Slika"
    # message_content = message_content[0:20] + "..."

    try:
        # Collect all user tokens with active notification settings
        tokens = []
        users_ref = db.collection('users')
        snapshot = users_ref.get()
        for doc in snapshot:
            user_data = doc.to_dict()
            if user_data.get('notificationSettings', False):  # Check if notifications are enabled
                token = user_data.get('token')
                if token:
                    tokens.append(token)

        # Prepare the notification message
        notification = messaging.Notification(
            title=f"Nova poruka u {room_mapping.get(room_name, room_name)}",
            body=message_content
        )

        # Send the notification to each token
        for token in tokens:
            message = messaging.Message(
                notification=notification,
                token=token
            )
            response = messaging.send(message)
            print(f"Successfully sent message to {token}: {response}")

    except Exception as e:
        print(f"Error while sending notifications: {e}")
