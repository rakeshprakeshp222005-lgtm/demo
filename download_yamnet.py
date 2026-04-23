import urllib.request

try:
    # Try downloading from a known TF Hub mirror or direct link
    url = "https://tfhub.dev/google/lite-model/yamnet/classification/tflite/1?lite-format=tflite"
    urllib.request.urlretrieve(url, "c:/Users/ASUS/Desktop/demo/assets/models/yamnet.tflite")
    print("Downloaded yamnet.tflite")
except Exception as e:
    print(f"Failed: {e}")
