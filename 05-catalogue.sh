#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop'
logs_file=${logs_folder}/${0}.log"
domian_name="daws92k.store"
scripts_dir=$(dirname "$(realpath "$0")")
R="\e[31m"
G='\e[32m"
Y="\e[33m"
N="\e[34m"

if [ $user_id -ne 0 ];then
   echo "Please run this script with sudo access.."
   exit 1
fi

mkdir -p $logs_folder

timestamp(){
     date "+%F %T"
}
validate(){
     if [ $1 -ne 0 ];then
        echo -e "$(timestamp) [ERROR] $(2)..$(R)FAILED$(N)" | tee -a $logs_file
     else
        echo -e "$(timestamp) [INFO] $(2)..$(G)SCCESS$(N)" | tee -a $logs_file
    fi
}

echo "$(timestamp) [INFO]  === SCript started Excution ==== " | tee -a $logs_file

dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y  &>> $logs_file
dnf install nodejs -y   $>> $logs_file
validate $? "Installing node js 24"

id roboshop &>> $logs_folder
if [ $? -ne 0 ];then
     useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop  &>> $logs_folder
     else
     echo -e "$(timestamp) [INFO] System user roboshop already exist...$(Y)SKIPPING$(N)"
fi

rm -rf /app
validate $? "Removing old code"
mkdir /app
curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip
validate $? "Downloading catalogue"

cd /app
unzip /tmp/catalogue.zip
validate $? "unzipping catalogue"

npm install  &>> $logs_file
validate $? "Installing dependences"

sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/catalogue.service"
cp "$script_dir/catalogue.service" vim /etc/systemd/system/catalogue.service

systemctl daemon-reload  &>> $logs_file
systemctl enable catalogue  &>> $logs_file
systemctl start catalogue  &>> $logs_file
validate $? "Start and enabling catalogue"

cp "$scripts_dir/mongo.repo" vim /etc/yum.repos.d/mongo.repo
validate $? "Adding mongo repo"

dnf install mongodb-mongosh -y &>> $log_folder
validate $? "Installing Mongodb Client"

product_Count=$(mongosh --host "mongodb.$domain_name" --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()')
validate $? "Connecting to Mongodb"

if [ $? -eq 0 ];then
     mongosh --host <MONGODB-SERVER-IPADDRESS> </app/db/master-data.js
     validate $? "Loading Products"
else
     echo -e "$(timestamp) [INFO] Products are already loaded...$(Y)SKIPPING$(N)"
fi

systemctl restart catalogue
validate $? "Restarting catalogue"

echo "$(timestamp) [INFO] Script Completed in $SECONDS seconds"
echo "$9timestamp) [INFO] === Script completed Execution ===" | tee -a $logs_file