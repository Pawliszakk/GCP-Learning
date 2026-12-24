```bash
# --- variables ---
export PROJECT_ID=gcp-learning-517007
export SA_NAME=terraform
export SA_EMAIL=${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com
export ME=$(gcloud config get account)

# --- enable required APIs (iamcredentials = impersonation tokens) ---
gcloud services enable iam.googleapis.com iamcredentials.googleapis.com \
  cloudresourcemanager.googleapis.com serviceusage.googleapis.com \
  compute.googleapis.com --project=$PROJECT_ID

# --- create service account for Terraform ---
gcloud iam service-accounts create $SA_NAME \
  --display-name="Terraform" --project=$PROJECT_ID

# --- SA permissions on the project (editor is enough for the lab) ---
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:$SA_EMAIL" --role="roles/editor"

# --- allow yourself to impersonate the SA (propagation 1-2 min) ---
gcloud iam service-accounts add-iam-policy-binding $SA_EMAIL \
  --member="user:$ME" --role="roles/iam.serviceAccountTokenCreator" \
  --project=$PROJECT_ID

# --- allow peering role ---
gcloud projects add-iam-policy-binding $PROJECT_ID \
  --member="serviceAccount:$SA_EMAIL" \
  --role="roles/servicenetworking.networksAdmin"

# --- ADC: credentials for Terraform (you log in as yourself) ---
gcloud auth application-default login
gcloud auth application-default set-quota-project $PROJECT_ID


# --- test: run a command as the SA ---
gcloud compute networks list --project=$PROJECT_ID \
  --impersonate-service-account=$SA_EMAIL

# --- make Terraform run as the SA (alternative to setting it in the provider) ---
export GOOGLE_IMPERSONATE_SERVICE_ACCOUNT=$SA_EMAIL
```