const admin = require("../config/firebase");

const sendNotification = async ({
  token,
  title,
  body,
  data = {},
}) => {
  try {

    if (!token) {
      console.log("No FCM token found");
      return;
    }

    const message = {
      token,

      notification: {
        title,
        body,
      },

      data,

      android: {
        priority: "high",
        notification: {
          sound: "default",
        },
      },

      apns: {
        payload: {
          aps: {
            sound: "default",
          },
        },
      },
    };

    const response = await admin.messaging().send(message);

    console.log("Notification sent:", response);

  } catch (error) {
    console.error("FCM Send Error:", error.message);
  }
};

module.exports = sendNotification;