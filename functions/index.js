const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendOrderNotification = functions.https.onCall(
    async (data, context) => {
      const {
        fcmToken,
        orderId,
        title,
        body,
        imageUrl,
      } = data;

      if (!fcmToken || !orderId) {
        throw new functions.https.HttpsError(
            "invalid-argument",
            "FCM token and orderId are required",
        );
      }

      const message = {
        token: fcmToken,
        notification: {
          title: title || "Order Update",
          body: body || `Update for order ${orderId}`,
        },
        data: {
          type: "order",
          orderId: orderId,
          image: imageUrl || "",
        },
        android: {
          notification: {
            channelId: "orders_channel",
            imageUrl: imageUrl || undefined,
          },
        },
      };

      await admin.messaging().send(message);

      return {success: true};
    },
);
