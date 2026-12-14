from PIL import Image, ImageDraw
import numpy as np

WIDTH = 512
HEIGHT = 512

# Read DSP-generated pixels
with open("bit_plane_3_pixels.txt", "r") as file:
    pixels = [int(line.strip()) for line in file if line.strip()]

# Verify pixel count
if len(pixels) != WIDTH * HEIGHT:
    raise ValueError("Incorrect pixel count")

# Verify binary pixel values
if any(p not in (0, 1) for p in pixels):
    raise ValueError("Invalid pixel value")

# Reconstruct binary image
pixel_array = np.array(pixels, dtype=np.uint8)
pixel_array = pixel_array.reshape((HEIGHT, WIDTH))

bit_plane_image = Image.fromarray(pixel_array * 255)
bit_plane_image.save("bit_plane_3_image.png")

# Load original image
original = Image.open("grayscale_4bit.png").convert("L")

# Create side-by-side comparison
comparison = Image.new(
    "RGB", (2 * WIDTH + 40, HEIGHT + 50), "white"
)

comparison.paste(original, (10, 40))
comparison.paste(bit_plane_image, (WIDTH + 30, 40))

draw = ImageDraw.Draw(comparison)

draw.text((10, 15), "Original 4-bit Grayscale", fill="black")
draw.text((WIDTH + 30, 15), "Bit Plane 3 (MSB)", fill="black")

comparison.save("bit_plane_3_comparison.png")
comparison.show()

print("Image reconstruction successful")
print("Processed pixels:", len(pixels))
print("Extracted bit plane: 3")