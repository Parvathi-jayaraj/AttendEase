# services/embedding_loader.py

import json

def load_embeddings():
    with open("embeddings/embeddings.json", "r") as f:
        return json.load(f)