import os
import sys

def bootstrap():
    # Target directory is the parent directory of where this script is located
    # if placed under scratch/felei_emergencynet/scripts/
    script_dir = os.path.dirname(os.path.abspath(__file__))
    workspace_root = os.path.dirname(script_dir)
    
    print(f"Bootstrapping Felei EmergencyNet Workspace at: {workspace_root}")
    
    directories = [
        "docs",
        "docs/manuals",
        "docs/images",
        "hardware",
        "hardware/cad",
        "hardware/pcb",
        "software",
        "software/flutter",
        "software/server",
        "software/server/docker",
        "software/server/mqtt",
        "software/server/matrix",
        "software/server/voice",
        "software/server/web",
        "software/server/ai",
        "scripts",
        "scripts/templates",
        "deployment",
        "training",
        "tests"
    ]
    
    for folder in directories:
        target_path = os.path.join(workspace_root, folder)
        if not os.path.exists(target_path):
            os.makedirs(target_path)
            print(f"[CREATED] {folder}")
        else:
            print(f"[EXISTS]  {folder}")
            
    print("\nWorkspace scaffolding completed successfully.")

if __name__ == "__main__":
    bootstrap()
