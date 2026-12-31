# Spring Boot + Docker + Jenkins demo

A small Spring Boot 3.4.5 / Java 17 service. Jenkins builds a Docker image, runs the Maven tests as part of the Docker build, starts the container, and checks the HTTP endpoint.

## What you need on Windows

1. JDK 17 (for running Maven locally if desired).
2. Git.
3. Docker Desktop, started and showing **Engine running**.
4. Jenkins running (your Jenkins WAR can run in a PowerShell window).
5. Jenkins Pipeline and Git plugins.
6. A GitHub repository containing this project (public is simplest for the first exercise).

## Run locally before Jenkins

From this folder:

```powershell
docker version
docker compose version
docker compose up --build -d
docker compose ps
```

Open:

- http://localhost:8081/api/hello

Expected JSON:

```json
{
  "message": "Hello! Your Spring Boot service is running in Docker.",
  "application": "jenkins-docker-demo",
  "status": "UP"
}
```

Stop the container:

```powershell
docker compose down
```

## Push the project to GitHub

Create an empty GitHub repository, then run these commands from this folder (replace the URL):

```powershell
git init
git add .
git commit -m "Add Spring Boot Docker Jenkins demo"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/springboot-jenkins-docker-demo.git
git push -u origin main
```

For a private repository, add a GitHub credential in Jenkins and select it in the job's Git SCM configuration.

## Configure Jenkins on Windows

1. Start Docker Desktop and wait until its engine is running.
2. Start Jenkins. If you downloaded `jenkins.war`, open PowerShell in its download folder and run `java -jar jenkins.war`. Keep that window open. If you installed Jenkins as a Windows service, start the service instead.
3. Open http://localhost:8080.
4. In **Manage Jenkins → Plugins**, ensure **Pipeline** and **Git** are installed.
5. In **Manage Jenkins → Tools**, configure Git if Jenkins does not detect it automatically. This pipeline does not need a Jenkins JDK or Maven tool because Docker provides Maven and Java for the build.
6. Important: Jenkins must be able to execute `docker` and `docker compose`. In the same Windows account/environment used to launch Jenkins, run `docker version` and `docker compose version`. If Jenkins is a Windows service, its service account must have Docker CLI access and permission to use the Docker Desktop engine. Restart Jenkins after changing PATH. A WAR launched from PowerShell normally inherits that PowerShell user's PATH.

## Create the Jenkins Pipeline job

1. Jenkins Dashboard → **New Item**.
2. Enter `springboot-docker-deploy`.
3. Select **Pipeline** → OK.
4. Under **Pipeline**, set **Definition** to **Pipeline script from SCM**.
5. Set **SCM** to **Git**.
6. Enter your GitHub repository URL.
7. Set branch to `*/main`.
8. Set **Script Path** to `Jenkinsfile`.
9. Save, then click **Build Now**.

For a public repository, credentials can be left as none. For a private repository, create a Jenkins credential and select it.

## What the Jenkinsfile does

- **Checkout:** Jenkins checks out the Git repository before running the Jenkinsfile. The stage prints a message so the checkout stage is visible.
- **Build Docker image and run tests:** `docker compose build app` reads the Dockerfile. The Dockerfile uses a Maven/Java 17 build image and runs `mvn clean package`. That compiles the code, runs tests, and packages the JAR. If a test fails, the image build and pipeline fail.
- **Deploy container:** `docker compose up -d` creates/updates the container in the background. `--remove-orphans` removes containers from this Compose project that are no longer in the Compose file.
- **Verify deployment:** PowerShell calls the endpoint and fails the stage if the service does not return `status: UP`.

## Verify and troubleshoot

- App URL: http://localhost:8081/api/hello
- Jenkins UI: http://localhost:8080
- Container status: `docker compose ps`
- Application logs: `docker compose logs -f app`
- Stop app: `docker compose down`
- Rebuild and deploy manually: `docker compose up --build -d`

If port 8081 is already in use, change the left side of the `ports` mapping in `compose.yaml`, for example `8082:8080`, and update the Jenkinsfile verification URL to `http://localhost:8082/api/hello`.

## Important learning note

This exercise deploys to the same computer that runs Docker Desktop. It is a local learning deployment, not a public internet deployment. To give other people a public URL, deploy the container to a cloud or Linux server and configure networking, firewall rules, DNS, HTTPS, secrets, and monitoring. Do not expose the Jenkins dashboard publicly without securing it.
