echo "=== with fix ($1)"; python -m pytest tests/synthetic -q 2>&1 | tail -3
echo "=== stat test repeated 60x"; python - <<'P'
import subprocess,sys
f=0
for i in range(3):
    r=subprocess.run([sys.executable,"-m","pytest","-q","tests/synthetic/test_synthetic_model.py"]+["-p","no:randomly"][:0]+["-k","fires_at_saved"],capture_output=True,text=True); f+=r.returncode!=0
import pathlib,tempfile,torch
import tests.synthetic.test_synthetic_model as t
for i in range(60):
    torch.seed()
    try: t.test_synthetic_model_with_correlation_fires_at_saved_probabilities_after_loading(pathlib.Path(tempfile.mkdtemp()))
    except AssertionError as e: f+=1
print("failures", f)
P
if [ "$1" = 3.x ]; then ruff check .; ruff format --check .; pyright 2>&1 | tail -4; else pyright sae_lens/synthetic 2>&1 | tail -3; fi
git checkout -q HEAD~1 -- sae_lens
echo "=== base source, new tests ($1)"; python -m pytest tests/synthetic/test_synthetic_model.py tests/synthetic/test_activation_generator.py -q 2>&1 | grep -E "FAILED|passed|failed"
git checkout -q HEAD -- sae_lens
echo "=== full suite"; python -m pytest tests -q 2>&1 | tail -12
