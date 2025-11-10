from fastapi import FastAPI, Form
from fastapi.responses import HTMLResponse, JSONResponse
import subprocess
import pathlib

# Initialize FastAPI app
app = FastAPI(title="Mini IDP Portal")

# Define important paths
ROOT = pathlib.Path(__file__).resolve().parents[2]  # reach repo root
TEMPLATES_DIR = ROOT / "templates"
SCRIPTS_DIR = ROOT / "scripts"

# -------------------------------
# Home route (HTML form)
# -------------------------------
@app.get("/", response_class=HTMLResponse)
def index():
    templates = [p.name for p in TEMPLATES_DIR.iterdir() if p.is_dir()]
    html = f"""
    <html><body style="font-family:Arial; padding:20px;">
    <h2>🚀 Mini IDP – Deploy a Microservice</h2>
    <form method='post' action='/deploy'>
      <label><b>Template:</b></label><br>
      <select name='template'>
        {''.join([f"<option value='{t}'>{t}</option>" for t in templates])}
      </select>
      <br><br>
      <label><b>GitHub Owner (username/org):</b></label><br>
      <input name='owner' required style='width:300px;'/>
      <br><br>
      <label><b>Repository Name:</b></label><br>
      <input name='repo' required style='width:300px;'/>
      <br><br>
      <label><b>Kubernetes Namespace:</b></label><br>
      <input name='namespace' value='default' style='width:300px;'/>
      <br><br>
      <button type='submit' style='padding:8px 16px; background:#007bff; color:white; border:none; border-radius:4px;'>Deploy</button>
    </form>
    </body></html>
    """
    return HTMLResponse(html)

# -------------------------------
# Deploy endpoint
# -------------------------------
@app.post("/deploy")
def deploy(
    template: str = Form(...),
    owner: str = Form(...),
    repo: str = Form(...),
    namespace: str = Form("default")
):
    template_path = TEMPLATES_DIR / template
    if not template_path.exists():
        return JSONResponse({"error": "Template not found"}, status_code=404)

    # 1️⃣ Create GitHub repo from template using gh CLI
    try:
        subprocess.check_call([
            "bash", str(SCRIPTS_DIR / "create_github_repo.sh"),
            owner, repo, str(template_path)
        ])
    except subprocess.CalledProcessError as e:
        return JSONResponse({"error": f"GitHub repo creation failed: {e}"}, status_code=500)

    # 2️⃣ Register ArgoCD application
    repo_url = f"https://github.com/{owner}/{repo}"
    helm_path = "helm-chart"
    app_name = repo

