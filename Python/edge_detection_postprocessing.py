from PIL import Image, ImageDraw
import numpy as np

WIDTH = 512
HEIGHT = 512
TOTAL_PIXELS = WIDTH * HEIGHT

THRESHOLD = 1
ENHANCEMENT_FACTOR = 3

# Read edge-detected pixels
with open("edge_detection_pixels.txt", "r") as file:
    pixels = [
        int(line.strip())
        for line in file
        if line.strip()
    ]

# Verify pixel count
if len(pixels) != TOTAL_PIXELS:
    raise ValueError("Incorrect pixel count")

# Verify pixel range
if any(p < 0 or p > 15 for p in pixels):
    raise ValueError("Invalid 4-bit pixel value")

# Reshape processed pixels
pixel_array = np.array(pixels, dtype=np.uint8)
pixel_array = pixel_array.reshape((HEIGHT, WIDTH))

# Load original grayscale image
original = Image.open("grayscale_4bit.png").convert("L")

if original.size != (WIDTH, HEIGHT):
    raise ValueError("Original image resolution mismatch")

# Convert original image to 4-bit pixel values
original_pixels = np.array(original, dtype=np.int16) // 17

# Initialize expected output
expected = np.zeros((HEIGHT, WIDTH), dtype=np.int16)

# Calculate absolute difference between neighbouring pixels
difference = np.abs(
    original_pixels[:, 1:] - original_pixels[:, :-1]
)

# Apply threshold, MAC enhancement and saturation
expected[:, 1:] = np.where(
    difference < THRESHOLD,
    0,
    np.minimum(ENHANCEMENT_FACTOR * difference, 15)
)

# Independently verify DSP output
if not np.array_equal(pixel_array, expected):
    raise ValueError("Edge detection verification failed")

# Reconstruct edge-detected image
edge_image = Image.fromarray(pixel_array * 17)
edge_image.save("edge_detection_image.png")

# Create comparison image
comparison = Image.new(
    "RGB", (2 * WIDTH + 40, HEIGHT + 50), "white"
)

comparison.paste(original, (10, 40))
comparison.paste(edge_image, (WIDTH + 30, 40))

draw = ImageDraw.Draw(comparison)

# Add image titles
draw.text(
    (10, 15),
    "Original 4-bit Grayscale",
    fill="black"
)

draw.text(
    (WIDTH + 30, 15),
    f"Edge Detection (MAC x{ENHANCEMENT_FACTOR}, Threshold={THRESHOLD})",
    fill="black"
)

# Save and display comparison
comparison.save("edge_detection_comparison.png")
comparison.show()

# Display verification summary
print("----------------------------------------")
print("EDGE DETECTION VERIFICATION SUMMARY")
print("----------------------------------------")
print("Image reconstruction successful")
print("Processed pixels:", len(pixels))
print("Enhancement factor:", ENHANCEMENT_FACTOR)
print("Threshold:", THRESHOLD)
print("Edge detection verification: 100% MATCH")
print("----------------------------------------")