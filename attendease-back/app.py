
from flask import Flask, request, jsonify
import cv2
import numpy as np
from PIL import Image
import io
from deepface import DeepFace
from numpy import dot
from numpy.linalg import norm
import firebase_admin
from firebase_admin import credentials, firestore

app = Flask(__name__)

# =========================
# FIREBASE INIT
# =========================
cred = credentials.Certificate("firebase_key.json")
firebase_admin.initialize_app(cred)

db = firestore.client()

# =========================
# COSINE SIMILARITY
# =========================
def cosine_similarity(a, b):
    a = np.array(a)
    b = np.array(b)
    return dot(a, b) / (norm(a) * norm(b) + 1e-10)

# =========================
# HEALTH CHECK
# =========================
@app.route('/', methods=['GET'])
def home():
    return jsonify({
        "message": "AttendEase AI Server Running 🚀"
    })

# =========================
# GENERATE EMBEDDING
# =========================
@app.route('/generate-embedding', methods=['POST'])
def generate_embedding():
    try:
        file = request.files['image']

        img_bytes = file.read()
        nparr = np.frombuffer(img_bytes, np.uint8)
        img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)

        embedding_obj = DeepFace.represent(
            img_path=img,
            model_name="Facenet",
            enforce_detection=False
        )

        embedding = embedding_obj[0]["embedding"]

        return jsonify({
            "embedding": embedding
        })

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# =========================
# IMAGE TEST ROUTE
# =========================
@app.route('/upload-image', methods=['POST'])
def upload_image():
    try:
        file = request.files['image']
        image_bytes = file.read()

        image = Image.open(io.BytesIO(image_bytes))
        image = np.array(image)
        image = cv2.cvtColor(image, cv2.COLOR_RGB2BGR)

        height, width, channels = image.shape

        return jsonify({
            "message": "Image received successfully ✅",
            "width": width,
            "height": height,
            "channels": channels
        })

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# =========================
# FACE RECOGNITION (REAL FIRESTORE SYSTEM)
# =========================
@app.route('/recognize', methods=['POST'])
def recognize_faces():
    try:
        if 'image' not in request.files:
            return jsonify({"error": "No image provided"}), 400

        file = request.files['image']
        image_bytes = file.read()

        image = Image.open(io.BytesIO(image_bytes))
        image = np.array(image)
        image = cv2.cvtColor(image, cv2.COLOR_RGB2BGR)

        faces = DeepFace.extract_faces(
            img_path=image,
            detector_backend="opencv",
            enforce_detection=False
        )

        print("Faces detected:", len(faces))

        # =========================
        # FETCH STUDENTS FROM FIRESTORE
        # =========================
        students_ref = db.collection('students').stream()

        students = []

        for doc in students_ref:

            data = doc.to_dict()

            print(data)

            embeddings_data = data.get("faceEmbeddings")

            if not embeddings_data:
                continue

            students.append({
                "id": doc.id,
                "name": data.get("name"),

                "embeddings": [
                    embeddings_data.get("embedding1", []),
                    embeddings_data.get("embedding2", []),
                    embeddings_data.get("embedding3", []),
                    embeddings_data.get("embedding4", []),
                ]
            })
        print(students)
        present_students = []
        unknown_faces = 0

        # =========================
        # FACE MATCHING
        # =========================
        for face in faces:

            face_img = face["face"]

            temp_face_path = "temp_face.jpg"

            cv2.imwrite(
                temp_face_path,
                (face_img * 255).astype(np.uint8)
            )

            embedding_obj = DeepFace.represent(
                img_path=temp_face_path,
                model_name="Facenet",
                detector_backend="opencv",
                enforce_detection=False
            )

            embedding = embedding_obj[0]["embedding"]

            best_match = None
            best_score = 0

            for student in students:

                # student_best_similarity = 0

                # for stored_embedding in student["embeddings"]:

                #     if not stored_embedding:
                #         continue

                # similarity = cosine_similarity(
                #     np.array(embedding),
                #     np.array(stored_embedding)
                # )

                # if similarity > student_best_similarity:
                #     student_best_similarity = similarity

                similarities = []

                for stored_embedding in student["embeddings"]:

                    if not stored_embedding:
                        continue

                    similarity = cosine_similarity(
                        np.array(embedding),
                        np.array(stored_embedding)
                    )

                    similarities.append(similarity)

                if not similarities:
                    continue

                student_avg_similarity = (
                    sum(similarities) / len(similarities)
                )

                print(
                    f"{student['name']} => "
                    f"{student_avg_similarity:.4f}"
                )

                if student_avg_similarity > best_score:
                    best_score = student_avg_similarity
                    best_match = student

            # if student_best_similarity > best_score:
            #     best_score = student_best_similarity
            #     best_match = student

            # =========================
            # THRESHOLD DECISION
            # =========================
            if best_score > 0.50 and best_match:

                already_added = any(
                    s["studentId"] == best_match["id"]
                    for s in present_students
                )

                if not already_added:
                    present_students.append({
                        "name": best_match["name"],
                        "studentId": best_match["id"]
                    })

            else:
                unknown_faces += 1

        return jsonify({
            "presentStudents": present_students,
            "unknownFaces": unknown_faces
        })

    # except Exception as e:
    #     return jsonify({"error": str(e)}), 500
    except Exception as e:
        print("ERROR:", str(e))
        import traceback
        traceback.print_exc()

        return jsonify({
            "error": str(e)
        }), 500

# =========================
# RUN SERVER
# =========================
if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)