# Laboratorio Módulo 8 – Pipeline de CI/CD

App Flask simple en Docker. En cada push a `main`, GitHub Actions:

1. Corre las pruebas (pytest).
2. Construye la imagen Docker.
3. La sube a Amazon ECR (etiqueta = commit).
4. Despliega la nueva versión en Amazon ECS Fargate y comprueba que responde.

La infraestructura (ECR, red, ECS y el rol OIDC para GitHub) está en `infra/lab8.yaml` (CloudFormation).
