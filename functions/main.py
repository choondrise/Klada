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

def messaging_function(data, context):
    # source = context.resource.split("/")[6]
    tokens = []
    users_ref = db.collection('users')
    snapshot = users_ref.get()
    for doc in snapshot:
        user_data = doc.to_dict()
        if 'token' in user_data:
            if user_data['notificationSettings'] == True:
                tokens.append(user_data['token'])

    try:
        message = messaging.Message(
            notification=messaging.Notification(
                title='Nova poruka',
                body='Novi tip za vas'
            )
        )

        for token in tokens:
            message.token = token
            response = messaging.send(message)
            print('Successfully sent message:', response)
    except Exception as e:
        print('Error sending notification:', e)
