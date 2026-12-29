  const { onSchedule } = require("firebase-functions/v2/scheduler");
  const logger = require("firebase-functions/logger");
  const admin = require("firebase-admin");

  admin.initializeApp();
  const db = admin.firestore();

  exports.releaseExpiredAssignments = onSchedule(
    {
      schedule: "every 1 minutes",
      timeZone: "UTC",
    },
    async () => {
      const now = admin.firestore.Timestamp.now();

      logger.info("Running releaseExpiredAssignments job");

      const snapshot = await db
        .collection("appointments")
        .where("status", "==", "assigned_by_admin")
        .where("expiresAt", "<=", now)
        .get();

      if (snapshot.empty) {
        logger.info("No expired assignments found");
        return;
      }

      const batch = db.batch();

      snapshot.docs.forEach((doc) => {
        logger.info(`Releasing appointment ${doc.id}`);

        batch.update(doc.ref, {
          status: "created",
          assignedNurseId: null,
          assignedAt: null,
          expiresAt: null,
          nurseResponse: null,
          nurseRespondedAt: null,
          isLocked: false,
        });
      });

      await batch.commit();
      logger.info(`Released ${snapshot.size} expired assignments`);
    }
  );
