# Put AgriVision AI online

These steps have not been run with a real account yet. Correct this page where a step differs.

## 1. MongoDB Atlas

1. Create a free M0 cluster at https://cloud.mongodb.com, in a region near the API.
2. Create a database user with a long generated password, and only the role
   `readWrite` on the database `agrivision`.
3. Cloud Run has no fixed address, so the network access list must allow `0.0.0.0/0`. The
   password and TLS protect the database. Never share the connection string.
4. Copy the connection string (`mongodb+srv://...`).

## 2. Google Cloud

Use the Google Cloud project that belongs to the Firebase project. Billing must be on. Set a
budget alert first. Run this once in Cloud Shell, with your own values:

```
PROJECT=your-project-id
REPO=owner/repository
REGION=asia-south1
NUMBER=$(gcloud projects describe $PROJECT --format='value(projectNumber)')
gcloud config set project $PROJECT
gcloud services enable run.googleapis.com cloudbuild.googleapis.com \
  artifactregistry.googleapis.com secretmanager.googleapis.com iamcredentials.googleapis.com \
  storage.googleapis.com

# The account that the API runs as. It may read one secret, look up and delete Firebase
# users (a farmer can delete the account), and use the photo bucket.
gcloud iam service-accounts create agrivision-api
API=agrivision-api@$PROJECT.iam.gserviceaccount.com
read -rs -p "MongoDB connection string: " URI
printf %s "$URI" | gcloud secrets create mongodb-uri --data-file=-
gcloud secrets add-iam-policy-binding mongodb-uri \
  --member=serviceAccount:$API --role=roles/secretmanager.secretAccessor
gcloud projects add-iam-policy-binding $PROJECT \
  --member=serviceAccount:$API --role=roles/firebaseauth.admin

# The private bucket for photos that farmers agreed to share. Nobody can make it public. Deleted
# photos are gone at once, because a farmer who deletes the account expects that.
gcloud storage buckets create gs://$PROJECT-photos --location=$REGION \
  --uniform-bucket-level-access --public-access-prevention --soft-delete-duration=0
gcloud storage buckets add-iam-policy-binding gs://$PROJECT-photos \
  --member=serviceAccount:$API --role=roles/storage.objectUser

# The account that the dashboard runs as. It needs no rights.
gcloud iam service-accounts create agrivision-dashboard

# The account that GitHub Actions deploys with.
gcloud iam service-accounts create github-deploy
DEPLOY=github-deploy@$PROJECT.iam.gserviceaccount.com
for ROLE in run.admin run.sourceDeveloper iam.serviceAccountUser serviceusage.serviceUsageConsumer \
  cloudbuild.builds.editor artifactregistry.admin storage.admin; do
  gcloud projects add-iam-policy-binding $PROJECT \
    --member=serviceAccount:$DEPLOY --role=roles/$ROLE
done
gcloud projects add-iam-policy-binding $PROJECT \
  --member=serviceAccount:$NUMBER-compute@developer.gserviceaccount.com --role=roles/run.builder

# GitHub signs in without a stored key, and only from this repository.
gcloud iam workload-identity-pools create github --location=global
gcloud iam workload-identity-pools providers create-oidc github \
  --location=global --workload-identity-pool=github \
  --issuer-uri=https://token.actions.githubusercontent.com \
  --attribute-mapping=google.subject=assertion.sub,attribute.repository=assertion.repository \
  --attribute-condition="assertion.repository=='$REPO'"
gcloud iam service-accounts add-iam-policy-binding $DEPLOY \
  --role=roles/iam.workloadIdentityUser \
  --member=principalSet://iam.googleapis.com/projects/$NUMBER/locations/global/workloadIdentityPools/github/attribute.repository/$REPO

# The addresses for the variables below.
echo "API_URL       https://agrivision-api-$NUMBER.$REGION.run.app"
echo "DASHBOARD_URL https://agrivision-dashboard-$NUMBER.$REGION.run.app"
```

In GitHub, open Settings > Secrets and variables > Actions > Variables and add:

| Variable | Value |
| --- | --- |
| `GCP_WORKLOAD_IDENTITY_PROVIDER` | `projects/NUMBER/locations/global/workloadIdentityPools/github/providers/github` |
| `GCP_DEPLOY_SERVICE_ACCOUNT` | `github-deploy@PROJECT.iam.gserviceaccount.com` |
| `GCP_RUNTIME_SERVICE_ACCOUNT` | `agrivision-api@PROJECT.iam.gserviceaccount.com` |
| `GCP_DASHBOARD_SERVICE_ACCOUNT` | `agrivision-dashboard@PROJECT.iam.gserviceaccount.com` |
| `GCP_REGION` | `asia-south1` |
| `PHOTO_BUCKET` | `PROJECT-photos` |
| `FIREBASE_PROJECT_ID` | the project id |
| `FIREBASE_API_KEY` | the `apiKey` of the web app in the Firebase console. It is public by design |
| `API_URL` | the address printed above, without a slash at the end |
| `DASHBOARD_URL` | the address printed above, without a slash at the end |

Then run Actions > Deploy API > Run workflow. The API is public. Every endpoint checks the user's token
except `/health`, `/accounts/check`, the published crop content, and `/analyses` and `/heatmap`, which
guests use too. Those two have a limit for each minute and address.

The server model is part of the code: commit `disease_detector.tflite` and `disease_detector.json` in
`backend/app/ai/models/` before you deploy. Without them the API works, but it does no analysis.

## 3. First data

On your computer, with `MONGODB_URI` of Atlas in `backend/.env`:

```
python -m scripts.seed_knowledge_base
python -m scripts.set_role your-email@example.com administrator
```

Register that email in the app first. Afterwards put the local values back in `.env`.

## 4. Dashboard on Cloud Run

The dashboard runs next to the API, in the same Google Cloud project, as the service
`agrivision-dashboard`. `dashboard/Dockerfile` builds it.

1. Run Actions > Deploy dashboard > Run workflow.
2. In Firebase, add the host of `DASHBOARD_URL` (without `https://`) to Authentication >
   Settings > Authorized domains.
3. Open `DASHBOARD_URL` and sign in. Cloud Run also shows a second address for the same service.
   Use only `DASHBOARD_URL`, because the API refuses requests from any other address (CORS).

The API address and the Firebase values are put into the pages during the build. After a change of
`API_URL`, `FIREBASE_API_KEY` or `FIREBASE_PROJECT_ID`, run the workflow again.

## Security checklist (NFR-05, TID6)

- [ ] `http://` to the API is redirected or refused.
- [ ] A request without a token gets 401, and a farmer gets 403 on the dashboard.
- [ ] No password, key or `.env` file is in the repository.
- [ ] The connection string is only in Secret Manager.
- [ ] The photo bucket is not public: opening the address of a photo in a browser gives 403.
- [ ] After deleting a test account, its photos and records are gone.
- [ ] App Check is enforced for Authentication after the app was tested with it.
