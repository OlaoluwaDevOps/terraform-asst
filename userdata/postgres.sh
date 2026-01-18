#!/bin/bash
apt update -y
apt install postgresql -y
systemctl start postgresql
systemctl enable postgresql
