# Firebase: data, security rules and how to deploy them

Owner: **Dev1**. Project id: `smart-health-96efc`.

## 1. Who stores what

| Where | What | Owner | Rules |
|---|---|---|---|
| Firestore `users/{uid}` | profile: name, phone, blood type, date of birth, gender, allergies, emergency contact, `isProfileCompleted` | Dev1 | only the signed-in owner can read / write / delete |
| Firestore `users/{uid}/records/{id}` | medical record **data** (title, category, doctor, date, amount, notes, `fileUrl`) | Dev5 | only the owner |
| Firestore `users/{uid}/donations/{id}` | donation history (planned) | Dev3 / Dev4 | only the owner |
| Firestore `doctors/{id}` | doctors list (planned) | Dev3 | read: any signed-in user. Write: nobody (filled by the seed script / admin) |
| Firestore `appointments/{id}`, `slots/{id}` | bookings and slot locks (planned) | Dev3 | owner via the `userId` field. **Draft: confirm the field names** |
| Storage `users/{uid}/profile.jpg` | profile photo | Dev1 | only the owner, images / PDF up to 10 MB |
| **Cloudinary** (not Firebase) | the **image files** of medical records. Only their URL is saved in `users/{uid}/records` | Dev5 | none from Firebase, see "Known limits" |
| SharedPreferences / Hive | onboarding flag, notification settings | Dev1 / Dev2 | local to the device |

Blood donation (Dev4) uses mock data for now: nothing in Firestore yet, so no rules.

**Default is deny.** A collection that is not in `firestore.rules` is blocked. If you add a new collection, add it to `lib/core/constants/firestore_paths.dart` and send Dev1 the rule you need (who can read, who can write).

## 2. Test the rules on the emulator first (no risk)

You need Node, Java and the Firebase CLI (`npm i -g firebase-tools`).

```powershell
# terminal 1, from smart_health_app/
firebase emulators:start

# terminal 2
cd scripts\seed
npm install
npm run seed          # demo accounts, password Demo1234

# terminal 3, from smart_health_app/
flutter run --dart-define=USE_EMULATOR=true
```

The emulator loads `firestore.rules` and `storage.rules`. Open `http://localhost:4000` to see data and denied requests.

Checklist (log in with `demo@smarthealth.test`):

- [ ] Profile -> Personal info: change the name, phone, photo. Save. It reopens with the new data.
- [ ] Profile -> Medical info: fill allergies and emergency contact. Save.
- [ ] Records tab: add a record, see it in the list, delete it.
- [ ] Account & privacy -> Delete my account (password `Demo1234`). The user disappears from Authentication and Firestore in the emulator UI.
- [ ] Sign up a new account, verify the email from the emulator UI, complete the profile.

If something shows `permission-denied`, the emulator UI shows which rule blocked it.

## 3. Deploy to the real project

Only Dev1 deploys. Do it **after** the checklist passes.

```powershell
firebase login
firebase use smart-health-96efc
firebase deploy --only firestore:rules,firestore:indexes
firebase deploy --only storage
```

- `deploy --only storage` fails with "Firebase Storage has not been set up" if Storage was never enabled in the Console. Enable it first (it may need the Blaze plan). The profile photo upload does not work on the real project until then.
- **Before the first deploy**, copy the current rules from Console -> Firestore -> Rules and Storage -> Rules into a text file. That is the rollback.
- **After** deploying, sign in on a real device and repeat the checklist items above on the real project.

Rollback: paste the saved rules back in the Console (Publish), or redeploy the previous commit.

## 4. Known limits (say them honestly in the demo)

- **Record images are on Cloudinary with a public URL.** Anyone who has the link can open the image. Firebase rules protect the record data, not the image file.
- The Cloudinary upload preset is unsigned, so anyone who knows the preset name can upload to that account.
- Deleting a record, or deleting the account, removes the Firestore data but **not** the image on Cloudinary (deleting there needs a secret key, which must not live in the app).
- Fix, if you want it: store the images in Firebase Storage under `users/{uid}/records/` (already allowed by `storage.rules`). It needs Storage enabled.
- Do not use real patient documents in the demo.
