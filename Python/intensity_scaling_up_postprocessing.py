from PIL import Image, ImageDraw
import numpy as np

WIDTH = 512
HEIGHT = 512

# Read DSP-generated pixels
with open("intensity_scaling_up_pixels.txt", "r") as file:
    pixels = [int(line.strip()) for line in file if line.strip()]

# Verify pixel count
if len(pixels) != WIDTH * HEIGHT:
    raise ValueError("Incorrect pixel count")

# Verify pixel range
if any(p < 0 or p > 15 for p in pixels):
    raise ValueError("Invalid pixel value")

# Convert into 2D pixel array
pixel_array = np.array(pixels, dtype=np.uint8)
pixel_array = pixel_array.reshape((HEIGHT, WIDTH))

# Convert 4-bit pixels into 8-bit display values
scaled_image = Image.fromarray(pixel_array * 17)
scaled_image.save("intensity_scaling_up_image.png")

# Load original image
original = Image.open("grayscale_4bit.png").convert("L")

# Create side-by-side comparison
comparison = Image.new(
    "RGB", (2 * WIDTH + 40, HEIGHT + 50), "white"
)

comparison.paste(original, (10, 40))
comparison.paste(scaled_image, (WIDTH + 30, 40))

draw = ImageDraw.Draw(comparison)

draw.text((10, 15), "Original 4-bit Grayscale", fill="black")
draw.text((WIDTH + 30, 15), "Intensity Scaling (x2)", fill="black")

comparison.save("intensity_scaling_up_comparison.png")
comparison.show()

print("Image reconstruction successful")
print("Processed pixels:", len(pixels))
print("Scaling factor: 2")