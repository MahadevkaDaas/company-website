pipeline {
    agent any

    parameters {
        string(name: 'EC2_INSTANCE_ID', defaultValue: '', description: 'EC2 instance ID')
        string(name: 'S3_BUCKET', defaultValue: '', description: 'Artifact bucket')
        string(name: 'AWS_REGION', defaultValue: 'us-east-1', description: 'AWS region')
    }

    stages {
        stage('Build') {
            steps {
                bat '"C:\\Tools\\apache-maven-3.10.3\\bin\\mvn.cmd" -B clean package'
            }
        }
        stage('Upload') {
            steps {
                bat "\"C:\\Users\\Deepak\\AppData\\Local\\Programs\\Amazon\\AWSCLIV2\\aws.exe\" s3 cp target\\app.jar s3://${S3_BUCKET}/app.jar --region ${AWS_REGION}"
            }
        }
        stage('Deploy') {
            steps {
                bat "powershell -NoProfile -ExecutionPolicy Bypass -File scripts\\deploy.ps1 -InstanceId ${EC2_INSTANCE_ID} -Bucket ${S3_BUCKET} -Region ${AWS_REGION}"
            }
        }
    }
}
