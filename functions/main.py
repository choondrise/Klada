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

cred = credentials.ApplicationDefault()
initialize_app(cred)

db = firestore.client()
firebase_functions.options.set_global_options(max_instances=10)

# @on_document_created(document="messages/{parentDocId}/messages/{messageId}")
def messaging_function(data, context):
    source = context.resource.split("/")[6]
    tokens = []
    users_ref = db.collection('users')
    snapshot = users_ref.get()
    for doc in snapshot:
        user_data = doc.to_dict()
        if 'token' in user_data:
            tokens.append(user_data['token'])

    try:
        message = messaging.Message(
            notification=messaging.Notification(
                title='New message in B11',
                body='Message from chat ' + str(source)
            )
        )

        for token in tokens:
            message.token = token
            response = messaging.send(message)
            print('Successfully sent message:', response)
    except Exception as e:
        print('Error sending notification:', e)


def send_expiry_notifications(data, context):
    # Calculate the date 7 days from now
    expiry_date_threshold = datetime.datetime.now() + datetime.timedelta(days=7)

    # Query users whose expiryDate is within the next 7 days
    users_ref = db.collection('users').where('expiryDate', '<=', expiry_date_threshold).get()

    # Send push notifications to these users
    for user in users_ref:
        user_data = user.to_dict()
        user_id = user.id
        # Send push notification using Firebase Cloud Messaging
        # Construct the message and send it to the user
        # Example:
        message = messaging.Message(
            data={
                'title': 'Subscription Expiry Reminder',
                'body': 'Your subscription is expiring in 7 days. Please renew it.',
            },
            token=user_data['token']
        )
        # Send the message
        messaging.send(message)

    return 'Expiry notifications sent successfully.'
