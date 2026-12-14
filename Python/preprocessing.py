from PIL import Image
import numpy as np
from pathlib import Path

# Image resolution
WIDTH = 512
HEIGHT = 512

# Locate input image
image_path = Path("input_image.jpg")

if not image_path.exists():
    image_path = Path("input_image.png")

# Read original image
original = Image.open(image_path)

# Convert to grayscale
gray = original.convert("L")

# Resize image
gray = gray.resize((WIDTH, HEIGHT))

# Convert image into pixel array
pixels_8bit = np.array(gray)

# Convert 8-bit pixels to 4-bit pixels
pixels_4bit = pixels_8bit // 16

# Save grayscale image
gray.save("grayscale_8bit.png")

# Reconstruct 4-bit image for viewing
display_pixels = pixels_4bit * 17
quantized = Image.fromarray(display_pixels)
quantized.save("grayscale_4bit.png")

# Save pixel values in hexadecimal format
with open("input_pixels.mem", "w") as file:
    for pixel in pixels_4bit.flatten():
        file.write(f"{pixel:X}\n")

# Print image information
print("Preprocessing completed successfully")
print("Image resolution:", WIDTH, "x", HEIGHT)
print("Total pixels:", pixels_4bit.size)
print("Minimum pixel value:", pixels_4bit.min())
print("Maximum pixel value:", pixels_4bit.max())

# Display images
original.show()
quantized.show()