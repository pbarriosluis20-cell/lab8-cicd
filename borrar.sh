#!/usr/bin/env bash
# Borra todo lo del laboratorio 8 en AWS (el repositorio de GitHub queda intacto)
export AWS_REGION=us-east-2
aws cloudformation delete-stack --stack-name lab8-cicd
aws cloudformation wait stack-delete-complete --stack-name lab8-cicd && echo "Todo borrado"
