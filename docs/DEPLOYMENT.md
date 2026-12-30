# Put AgriVision AI online

Step 3 was run on the AWS account of the team on 30 December 2026. The other steps have not been run
with a real account yet. Correct this page where a step differs.

| Part | Where | Cost |
| --- | --- | --- |
| API and dashboard | AWS Lambda, Sydney (`ap-southeast-2`) | Only when used. The [monthly free amount](https://aws.amazon.com/lambda/pricing/) is far more than a student project needs |
| Photos | S3, private | Cents for each gigabyte |
| Images of the two programs | ECR, the last three of each | Cents each month |
| Database | MongoDB Atlas M0 | Free |
| Sign-in | Firebase Authentication | Free, but every SMS costs money |

Set a budget alert first: AWS console > Billing > Budgets.

The region is Sydney because AWS gave the project this region at sign-up, and
[it cannot be changed](https://docs.aws.amazon.com/accounts/latest/reference/project-regions.html).
Every other region is refused. The database must be in the same region, or every request gets slow.

## 1. MongoDB Atlas

1. Create a free M0 cluster at https://cloud.mongodb.com, on AWS in Sydney (`ap-southeast-2`).
2. Create a database user with a long generated password, and only the role
   `readWrite` on the database `agrivision`.
3. Lambda has no fixed address, so the network access list must allow `0.0.0.0/0`. The
   password and TLS protect the database. Never share the connection string.
4. Copy the connection string (`mongodb+srv://...`).

## 2. Firebase

1. Create a project at https://console.firebase.google.com. In Authentication, turn on
   Email/Password and Phone.
2. Add a web app, and note its `apiKey` and the project id. Both are public by design.
3. Project settings > Service accounts > Generate new private key. The API needs this file to see that
   a sign-in was revoked, and to delete the sign-in of a farmer who deletes the account. The key can
   do everything in the Firebase project: never put it in the repository or in a chat, and delete the
   file after step 3.

## 3. AWS, once

Open CloudShell in the AWS console, in the region Sydney. Upload `infra/setup.yaml` and the key file of
Firebase (Actions > Upload file). Then run:

```
aws cloudformation deploy --stack-name agrivision-setup --template-file setup.yaml \
  --capabilities CAPABILITY_NAMED_IAM

read -rs -p "MongoDB connection string: " URI
aws ssm put-parameter --type SecureString --name /agrivision/mongodb_uri --value "$URI"
aws ssm put-parameter --type SecureString --name /agrivision/firebase_service_account \
  --value "$(cat the-key-file.json)"
rm the-key-file.json

aws cloudformation describe-stacks --stack-name agrivision-setup --query "Stacks[0].Outputs"
```

This makes the photo bucket, the places for the images, and three roles. GitHub signs in without a
stored key, only from the branch `main` of this repository, and it cannot change any role. If the
repository moves or is renamed, run the first command again with
`--parameter-overrides GitHubSubject=...`.

## 4. Deploy

In GitHub, open Settings > Secrets and variables > Actions > Variables and add:

| Variable | Value |
| --- | --- |
| `AWS_REGION` | `ap-southeast-2` |
| `AWS_DEPLOY_ROLE` | `DeployRole` from the output of step 3 |
| `FIREBASE_PROJECT_ID` | the project id |
| `FIREBASE_API_KEY` | the `apiKey` of the web app |

Then run Actions > Deploy > Run workflow. It tests and builds the API, puts it online, builds the
dashboard with the address of the API, and puts that online too. The summary of the run shows both
addresses. They stay the same after the next deploy.

Without the GitHub variables, the images can also be built on AWS: `infra/build.yaml` (stack
`agrivision-build`) makes a CodeBuild project. Start a build with `TARGET` = `api` or `dashboard`, and
for the dashboard also `API_URL`, `FIREBASE_API_KEY` and `FIREBASE_PROJECT_ID`. It builds the branch
`main`. The last line of the log is the address of the image, for the parameters `ApiImage` and
`DashboardImage` of `infra/app.yaml`.

In Firebase, add the host of the dashboard (without `https://`) to Authentication > Settings >
Authorized domains.

The API is public. Every endpoint checks the user's token except `/health`, `/accounts/check`, the
published crop content, and `/analyses` and `/heatmap`, which guests use too. Those have a limit for
each minute and address. Every Lambda instance counts on its own, so the limit only slows someone down.

The server model is part of the code: commit `disease_detector.tflite` and `disease_detector.json` in
`backend/app/ai/models/` before you deploy. Without them the API works, but it does no analysis.

## 5. First data

On your computer, with `MONGODB_URI` of Atlas in `backend/.env`:

```
python -m scripts.seed_knowledge_base
python -m scripts.set_role your-email@example.com administrator
```

Register that email in the app first. Afterwards put the local values back in `.env`.

## 6. The app

```
flutter build apk --release --dart-define=API_URL=<the address of the API, without a slash at the end>
```

## When something fails

- The logs are in CloudWatch > Log groups > `/aws/lambda/agrivision-api`. They are kept for 14 days.
- After a change of a secret, run Deploy again. The API reads the secrets only when it starts.
- The first request after a quiet time takes some seconds longer, because Lambda starts the program.

## Security checklist (NFR-05, TID6)

- [ ] `http://` to the API is redirected or refused.
- [ ] A request without a token gets 401, and a farmer gets 403 on the dashboard.
- [ ] Eleven quick requests to `/accounts/check`, each with another `X-Forwarded-For`, end with 429.
- [ ] No password, key or `.env` file is in the repository.
- [ ] The connection string and the Firebase key are only in Parameter Store.
- [ ] The photo bucket is not public: opening the address of a photo in a browser gives 403.
- [ ] After deleting a test account, its photos and records are gone.
- [ ] App Check is enforced for Authentication after the app was tested with it.
