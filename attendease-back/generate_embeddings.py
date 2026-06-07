import os
import json
from deepface import DeepFace

DATASET_PATH = "dataset"
OUTPUT_FILE = "embeddings/embeddings.json"

embeddings_db = {}

print("Generating embeddings...")

for img_name in os.listdir(DATASET_PATH):
    img_path = os.path.join(DATASET_PATH, img_name)

    try:
        
        
        faces = DeepFace.extract_faces(
            img_path=img_path,
            detector_backend="opencv",
            enforce_detection=False
        )

        if len(faces) == 0:
            continue

        face_img = faces[0]["face"]

        embedding = DeepFace.represent(
            img_path=face_img,
            model_name="Facenet",
            detector_backend="skip",
            enforce_detection=False
        )[0]["embedding"]
        

        student_name = os.path.splitext(img_name)[0]

        embeddings_db[student_name] = embedding

        print(f"Processed: {student_name}")

    except Exception as e:
        print(f"Error with {img_name}: {e}")

# Save embeddings
os.makedirs("embeddings", exist_ok=True)

with open(OUTPUT_FILE, "w") as f:
    json.dump(embeddings_db, f)

print("Embeddings saved successfully!")