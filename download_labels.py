import urllib.request

try:
    url = "https://raw.githubusercontent.com/tensorflow/models/master/research/audioset/yamnet/yamnet_class_map.csv"
    import csv
    import io
    response = urllib.request.urlopen(url)
    csv_data = response.read().decode('utf-8')
    reader = csv.reader(io.StringIO(csv_data))
    next(reader) # skip header
    labels = []
    for row in reader:
        labels.append(row[2]) # display_name
    
    with open("c:/Users/ASUS/Desktop/demo/assets/models/yamnet_labels.txt", "w") as f:
        f.write("\n".join(labels))
    print("Downloaded and parsed yamnet_labels.txt")
except Exception as e:
    print(f"Failed: {e}")
