// functions/index.js
const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

exports.authUserCreate = functions.auth.user().onCreate(async (user) => {
  const doc = {
    uid: user.uid,
    email: user.email || null,
    displayName: user.displayName || null,
    photoURL: user.photoURL || null,
    disabled: user.disabled || false,
    providerIds: (user.providerData || []).map((p) => p.providerId),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };
  await db.collection("auth_users").doc(user.uid).set(doc, {merge: true});
});

exports.authUserDelete = functions.auth.user().onDelete(async (user) => {
  try {
    await db.collection("auth_users").doc(user.uid).delete();
  } catch (e) {
    console.error("authUserDelete error", e); // zamiast /*ignore*/
  }
});
