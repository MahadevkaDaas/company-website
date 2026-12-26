1. Deploy the EC2 stack:
   `aws cloudformation deploy --template-file infra/ec2-setup.yaml --stack-name company-ec2 --capabilities CAPABILITY_IAM`
2. Deploy the pipeline stack:
   `aws cloudformation deploy --template-file infra/pipeline.yaml --stack-name company-pipeline --capabilities CAPABILITY_IAM --parameter-overrides GitHubRepo=OWNER/REPO`
3. Open the GitHub connection ARN from the `company-pipeline` outputs in the AWS Console and approve it.
4. Start the first run:
   `aws codepipeline start-pipeline-execution --name company-pipeline`
