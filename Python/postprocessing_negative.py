from PIL import Image, ImageDraw
import numpy as np

WIDTH = 512
HEIGHT = 512

# Read actual DSP output values
with open("negative_pixels.txt", "r") as file:
    pixels = [int(line.strip()) for line in file if line.strip()]

# Verify number of pixels
if len(pixels) != WIDTH * HEIGHT:
    raise ValueError(
        f"Expected {WIDTH * HEIGHT} pixels, received {len(pixels)}"
    )

# Verify pixel range
if any(p < 0 or p > 15 for p in pixels):
    raise ValueError("Invalid 4-bit pixel value")

# Convert 1D pixel array into 2D image
pixel_array = np.array(pixels, dtype=np.uint8)
pixel_array = pixel_array.reshape((HEIGHT, WIDTH))

# Convert 4-bit intensity to 8-bit for display
display_pixels = pixel_array * 17

# Reconstruct and save DSP output image
negative = Image.fromarray(display_pixels)
negative.save("negative_image.png")

# Read original quantized image
original = Image.open("grayscale_4bit.png").convert("L")

# Verify original image dimensions
if original.size != (WIDTH, HEIGHT):
    raise ValueError("Original image resolution mismatch")

# Create side-by-side comparison at actual resolution
comparison = Image.new(
    "RGB", (2 * WIDTH + 40, HEIGHT + 50), "white"
)

# Place original and negative images
comparison.paste(original, (10, 40))
comparison.paste(negative, (WIDTH + 30, 40))

# Add image titles
draw = ImageDraw.Draw(comparison)

draw.text(
    (10, 15),
    "Original 4-bit Grayscale",
    fill="black"
)

draw.text(
    (WIDTH + 30, 15),
    "DSP Generated Negative",
    fill="black"
)

# Save and display comparison
comparison.save("negative_comparison.png")
comparison.show()

# Display summary
print("Image reconstruction successful")
print("Image resolution:", WIDTH, "x", HEIGHT)
print("Processed pixels:", len(pixels))
print("Output saved: negative_image.png")
print("Comparison saved: negative_comparison.png")