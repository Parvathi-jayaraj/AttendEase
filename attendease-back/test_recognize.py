import requests

url = "http://127.0.0.1:5000/recognize"

file_path = "test.jpeg"  # 👈 put any classroom image here

with open(file_path, "rb") as f:
    files = {"image": f}
    response = requests.post(url, files=files)

print(response.json())