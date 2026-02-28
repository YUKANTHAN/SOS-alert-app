---
description: Push a file to a GitHub repository
---

## Prerequisites
- Git installed and available in PATH.
- A GitHub personal access token (PAT) with `repo` scope.
- The remote repository URL you want to push to (e.g., `https://github.com/JaganKumar18/women_safety.git`).
- The file you want to push (e.g., `backend/public/index.html`).

## Steps
1. **Navigate to the project directory**
   ```
   cd "c:/Users/jagan/my_project"
   ```
2. **Initialize Git repository (if not already initialized)**
   ```
   git init
   ```
3. **Add the remote origin** (replace with your repository URL)
   ```
   git remote add origin https://github.com/JaganKumar18/women_safety.git
   ```
   // turbo
4. **Configure authentication using a personal access token**
   ```
   git config --global credential.helper store
   ```
   Then, when prompted for username, use your GitHub username, and for password, paste the PAT.
5. **Stage the specific file**
   ```
   git add backend/public/index.html
   ```
6. **Commit the change**
   ```
   git commit -m "Add index.html to repository"
   ```
7. **Push to the remote repository**
   ```
   git push -u origin master
   ```
   // turbo

## Notes
- If the default branch is `main` instead of `master`, replace `master` with `main` in the push command.
- If the repository already contains commits, you may need to pull first to avoid conflicts:
  ```
  git pull origin master --rebase
  ```
- Ensure that the PAT is kept secure; do not commit it to the repository.

## Verification
- After pushing, visit the repository URL in a browser to confirm that `backend/public/index.html` appears in the file tree.
