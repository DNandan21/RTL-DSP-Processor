from PIL import Image, ImageDraw
import numpy as np

WIDTH = 512
HEIGHT = 512

# Read DSP-generated pixels
with open("intensity_scaling_down_pixels.txt", "r") as file:
    pixels = [int(line.strip()) for line in file if line.strip()]

# Verify pixel count
if len(pixels) != WIDTH * HEIGHT:
    raise ValueError("Incorrect pixel count")

# Verify output pixel range
if any(p < 0 or p > 7 for p in pixels):
    raise ValueError("Invalid pixel value")

# Reconstruct image
pixel_array = np.array(pixels, dtype=np.uint8)
pixel_array = pixel_array.reshape((HEIGHT, WIDTH))

scaled_image = Image.fromarray(pixel_array * 17)
scaled_image.save("intensity_scaling_down_image.png")

# Load original image
original = Image.open("grayscale_4bit.png").convert("L")

# Create comparison
comparison = Image.new(
    "RGB", (2 * WIDTH + 40, HEIGHT + 50), "white"
)

comparison.paste(original, (10, 40))
comparison.paste(scaled_image, (WIDTH + 30, 40))

draw = ImageDraw.Draw(comparison)

draw.text((10, 15), "Original 4-bit Grayscale", fill="black")
draw.text((WIDTH + 30, 15), "Intensity Scaling (x0.5)", fill="black")

comparison.save("intensity_scaling_down_comparison.png")
comparison.show()

print("Image reconstruction successful")
print("Processed pixels:", len(pixels))
print("Scaling factor: 0.5")