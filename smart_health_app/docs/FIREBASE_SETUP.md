# Firebase: data, security rules and how to deploy them

Owner: **Dev1**. Project id: `smart-health-96efc`.

**Firebase Storage is NOT used.** It is not enabled on the project (it needs the paid Blaze plan). Every image (profile photo and medical record scans) is uploaded to **Cloudinary**, and only its URL is saved in Firestore. Do not call `FirebaseStorage` in new code.

## 1. Who stores what

| Where | What | Owner | Rules |
|---|---|---|---|
| Firestore `users/{uid}` | profile: name, phone, blood type, date of birth, gender, allergies, emergency contact, `profilePicUrl`, `isProfileCompleted` | Dev1 | only the signed-in owner can read / write / delete |
| Firestore `users/{uid}/records/{id}` | medical record **data** (title, category, doctor, date, amount, notes, `fileUrl`) | Dev5 | only the owner |
| Firestore `users/{uid}/donations/{id}` | donation history (planned) | Dev3 / Dev4 | only the owner |
| Firestore `doctors/{id}` | doctors list (planned) | Dev3 | read: any signed-in user. Write: nobody (filled by the seed script / admin) |
| Firestore `appointments/{id}`, `slots/{id}` | bookings and slot locks (planned) | Dev3 | owner via the `userId` field. **Draft: confirm the field names** |
| **Cloudinary** (not Firebase) | the **image files**: profile photo and medical record scans. Only the URL is saved in Firestore (`profilePicUrl`, `fileUrl`) | Dev1 / Dev5 | none from Firebase, see "Known limits" |
| SharedPreferences / Hive | onboarding flag, notification settings | Dev1 / Dev2 | local to the device |

Blood donation (Dev4) uses mock data for now: nothing in Firestore yet, so no rules.

`storage.rules` is kept in the repo but is **not deployed** (Storage is off).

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

The emulator loads `firestore.rules`. Open `http://localhost:4000` to see data and denied requests. Images still go to the real Cloudinary account, so the phone needs internet.

Checklist (log in with `demo@smarthealth.test`):

- [ ] Profile -> Personal info: change the name, phone, photo. Save. It reopens with the new data.
- [ ] Profile -> Medical info: fill allergies and emergency contact. Save.
- [ ] Records tab: add a record, see it in the list, delete it.
- [ ] Account & privacy -> Delete my account (password `Demo1234`). The user disappears from Authentication and Firestore in the emulator UI.
- [ ] Sign up a new account, verify the email from the emulator UI, complete the profile (with and without a photo).

If something shows `permission-denied`, the emulator UI shows which rule blocked it.

## 3. Deploy to the real project

Only Dev1 deploys. Do it **after** the checklist passes.

```powershell
firebase login
firebase use smart-health-96efc
firebase deploy --only firestore:rules,firestore:indexes
```

Always use `--only firestore:...`. A plain `firebase deploy` also tries to deploy Storage and fails.

- **Before the first deploy**, copy the current rules from Console -> Firestore -> Rules into a text file. That is the rollback.
- **After** deploying, sign in on a real device (without `USE_EMULATOR`) and repeat the checklist items on the real project.

Rollback: paste the saved rules back in the Console (Publish), or redeploy the previous commit.

## 4. Known limits (say them honestly in the demo)

- **Images are on Cloudinary with a public URL.** Anyone who has the link can open the image. Firebase rules protect the Firestore data, not the image file.
- The Cloudinary upload preset is unsigned, so anyone who knows the preset name can upload to that account.
- Deleting a record, or deleting the account, removes the Firestore data (and so the links) but **not** the image on Cloudinary (deleting there needs a secret key, which must not live in the app).
- Fix, if you want it: enable Firebase Storage (Blaze plan) and store the images under `users/{uid}/...` (already covered by `storage.rules`).
- Do not use real patient documents or real photos in the demo.
