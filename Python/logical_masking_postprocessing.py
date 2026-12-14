from PIL import Image, ImageDraw
import numpy as np

WIDTH = 512
HEIGHT = 512

with open("logical_or_pixels.txt", "r") as file:
    pixels = [int(line.strip()) for line in file if line.strip()]

if len(pixels) != WIDTH * HEIGHT:
    raise ValueError("Incorrect pixel count")

if any(p < 0 or p > 15 for p in pixels):
    raise ValueError("Invalid 4-bit pixel value")

# Reconstruct the processed image
pixel_array = np.array(pixels, dtype=np.uint8).reshape((HEIGHT, WIDTH))
logical_image = Image.fromarray(pixel_array * 17)
logical_image.save("logical_or_image.png")

# Load original grayscale image
original = Image.open("grayscale_4bit.png").convert("L")

# Create comparison image
comparison = Image.new("RGB", (2 * WIDTH + 40, HEIGHT + 50), "white")
comparison.paste(original, (10, 40))
comparison.paste(logical_image, (WIDTH + 30, 40))

draw = ImageDraw.Draw(comparison)
draw.text((10, 15), "Original 4-bit Grayscale", fill="black")
draw.text((WIDTH + 30, 15), "OR Masking (1010)", fill="black")

comparison.save("logical_or_comparison.png")
comparison.show()

print("Image reconstruction successful")
print("Processed pixels:", len(pixels))