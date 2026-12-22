import os
import shutil

def rename_doctors(gender_path, prefix):
    if not os.path.exists(gender_path):
        return
    
    files = [f for f in os.listdir(gender_path) if f.lower().endswith(('.jpg', '.jpeg', '.png'))]
    for i, f in enumerate(files, 1):
        ext = os.path.splitext(f)[1]
        new_name = f"{prefix}_{i}{ext}"
        os.rename(os.path.join(gender_path, f), os.path.join(gender_path, new_name))
        print(f"Renamed {f} to {new_name}")

if __name__ == "__main__":
    base = r"c:\Users\DELL\OneDrive\Desktop\telemedicine\public\assets\doctors"
    rename_doctors(os.path.join(base, "female"), "female")
    rename_doctors(os.path.join(base, "male"), "male")
