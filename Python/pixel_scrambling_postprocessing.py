from PIL import Image, ImageDraw
import numpy as np

WIDTH = 512
HEIGHT = 512
TOTAL_PIXELS = WIDTH * HEIGHT

# Read scrambled pixel values
with open("scrambled_pixels.txt", "r") as file:
    scrambled = [int(line.strip()) for line in file if line.strip()]

# Read restored pixel values
with open("restored_pixels.txt", "r") as file:
    restored = [int(line.strip()) for line in file if line.strip()]

# Verify pixel counts
if len(scrambled) != TOTAL_PIXELS:
    raise ValueError("Incorrect scrambled pixel count")

if len(restored) != TOTAL_PIXELS:
    raise ValueError("Incorrect restored pixel count")

# Verify pixel ranges
if any(p < 0 or p > 4095 for p in scrambled):
    raise ValueError("Invalid 12-bit scrambled pixel")

if any(p < 0 or p > 15 for p in restored):
    raise ValueError("Invalid 4-bit restored pixel")

# Reconstruct scrambled image
scrambled_array = np.array(scrambled, dtype=np.uint16)
scrambled_array = scrambled_array.reshape((HEIGHT, WIDTH))

# Preserve full 12-bit scrambled data
Image.fromarray(scrambled_array).save("scrambled_12bit.png")

# Convert scrambled values to 8-bit for visualization
scrambled_display = (
    scrambled_array.astype(np.uint32) * 255 // 2055
).astype(np.uint8)

scrambled_image = Image.fromarray(scrambled_display)
scrambled_image.save("scrambled_image.png")

# Reconstruct restored image
restored_array = np.array(restored, dtype=np.uint8)
restored_array = restored_array.reshape((HEIGHT, WIDTH))

restored_image = Image.fromarray(restored_array * 17)
restored_image.save("restored_image.png")

# Load original grayscale image
original = Image.open("grayscale_4bit.png").convert("L")

# Verify exact image restoration
if not np.array_equal(np.array(original), np.array(restored_image)):
    raise ValueError("Image restoration failed")

# Create comparison image
comparison = Image.new(
    "RGB", (3 * WIDTH + 60, HEIGHT + 50), "white"
)

comparison.paste(original, (10, 40))
comparison.paste(scrambled_image, (WIDTH + 30, 40))
comparison.paste(restored_image, (2 * WIDTH + 50, 40))

draw = ImageDraw.Draw(comparison)

draw.text((10, 15), "Original Image", fill="black")
draw.text((WIDTH + 30, 15), "Scrambled (RR)", fill="black")
draw.text((2 * WIDTH + 50, 15), "Restored (RL)", fill="black")

comparison.save("pixel_scrambling_comparison.png")
comparison.show()

print("Image reconstruction successful")
print("Scrambled pixels:", len(scrambled))
print("Restored pixels:", len(restored))
print("Image restoration: 100% MATCH")