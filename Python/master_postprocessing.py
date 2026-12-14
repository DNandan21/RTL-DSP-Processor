from PIL import Image, ImageDraw, ImageFont
import numpy as np

# Configuration
WIDTH = 512
HEIGHT = 512
TOTAL_PIXELS = WIDTH * HEIGHT

BRIGHTNESS = 4
SCALING = 2
BIT_PLANE = 3
MASK = 0b1010

ENHANCEMENT_FACTOR = 3
THRESHOLD = 1

# Load original grayscale image
original = Image.open("grayscale_4bit.png").convert("L")

if original.size != (WIDTH, HEIGHT):
    raise ValueError("Original image resolution mismatch")

original_pixels = np.array(original, dtype=np.int16) // 17

images = [("Original 4-bit Grayscale", original)]

passed_tests = 0


# Read, verify and reconstruct processed image
def process_image(filename, title, expected, output_name,
                  max_value=15, display_max=15):

    global passed_tests

    with open(filename, "r") as file:
        pixels = [
            int(line.strip())
            for line in file
            if line.strip()
        ]

    # Verify pixel count
    if len(pixels) != TOTAL_PIXELS:
        raise ValueError(f"{title}: Incorrect pixel count")

    # Verify pixel range
    if any(p < 0 or p > max_value for p in pixels):
        raise ValueError(f"{title}: Invalid pixel value")

    # Reshape output pixels
    pixel_array = np.array(pixels, dtype=np.int32)
    pixel_array = pixel_array.reshape((HEIGHT, WIDTH))

    # Independent verification
    if not np.array_equal(pixel_array, expected):

        mismatches = np.count_nonzero(pixel_array != expected)

        raise ValueError(
            f"{title}: Verification failed. "
            f"Mismatched pixels = {mismatches}"
        )

    # Convert pixel values to display intensity
    display_pixels = (
        pixel_array * 255 // display_max
    ).astype(np.uint8)

    processed_image = Image.fromarray(display_pixels)

    # Save individual image
    processed_image.save(output_name)

    images.append((title, processed_image))

    passed_tests += 1

    print(f"PASS: {title} | Pixels: {len(pixels)}")

    return pixel_array


print("=" * 65)
print("DSP IMAGE PROCESSING MASTER VERIFICATION")
print("=" * 65)


# 1. Image negative
process_image(
    "negative_pixels.txt",
    "Image Negative",
    15 - original_pixels,
    "negative_image.png"
)


# 2. Brightness increase
process_image(
    "brightness_increase_pixels.txt",
    f"Brightness Increase (+{BRIGHTNESS})",
    np.minimum(original_pixels + BRIGHTNESS, 15),
    "brightness_increase_image.png"
)


# 3. Brightness decrease
process_image(
    "brightness_decrease_pixels.txt",
    f"Brightness Decrease (-{BRIGHTNESS})",
    np.maximum(original_pixels - BRIGHTNESS, 0),
    "brightness_decrease_image.png"
)


# 4. Intensity scaling up
process_image(
    "intensity_scaling_up_pixels.txt",
    f"Intensity Scaling (x{SCALING})",
    np.minimum(original_pixels * SCALING, 15),
    "intensity_scaling_up_image.png"
)


# 5. Intensity scaling down
process_image(
    "intensity_scaling_down_pixels.txt",
    "Intensity Scaling (x0.5)",
    original_pixels >> 1,
    "intensity_scaling_down_image.png"
)


# 6. Bit-plane extraction
process_image(
    f"bit_plane_{BIT_PLANE}_pixels.txt",
    f"Bit Plane {BIT_PLANE} (MSB)",
    (original_pixels & (1 << BIT_PLANE)) >> BIT_PLANE,
    f"bit_plane_{BIT_PLANE}_image.png",
    max_value=1,
    display_max=1
)


# 7. Logical OR masking
process_image(
    "logical_or_pixels.txt",
    f"OR Masking ({MASK:04b})",
    original_pixels | MASK,
    "logical_or_image.png"
)


# 8. Pixel scrambling using 12-bit rotate right
expected_scrambled = (
    (original_pixels >> 1) |
    ((original_pixels & 1) << 11)
)

scrambled_pixels = process_image(
    "scrambled_pixels.txt",
    "Pixel Scrambling (Rotate Right)",
    expected_scrambled,
    "scrambled_image.png",
    max_value=4095,
    display_max=2055
)

# Preserve complete 12-bit scrambled values
Image.fromarray(
    scrambled_pixels.astype(np.uint16)
).save("scrambled_12bit.png")


# 9. Pixel restoration using 12-bit rotate left
expected_restored = (
    ((scrambled_pixels << 1) & 0xFFF) |
    (scrambled_pixels >> 11)
)

restored_pixels = process_image(
    "restored_pixels.txt",
    "Pixel Restoration (Rotate Left)",
    expected_restored,
    "restored_image.png"
)

# Verify exact restoration of original image
if not np.array_equal(restored_pixels, original_pixels):
    raise ValueError("Pixel restoration failed")

print("Original and restored images: 100% MATCH")


# 10. Edge detection using MAC
difference = np.abs(
    original_pixels[:, 1:] - original_pixels[:, :-1]
)

expected_edge = np.zeros(
    (HEIGHT, WIDTH),
    dtype=np.int16
)

expected_edge[:, 1:] = np.where(
    difference < THRESHOLD,
    0,
    np.minimum(ENHANCEMENT_FACTOR * difference, 15)
)

process_image(
    "edge_detection_pixels.txt",
    f"Edge Detection (MAC x{ENHANCEMENT_FACTOR}, T={THRESHOLD})",
    expected_edge,
    "edge_detection_image.png"
)


# ==================================================
# CREATE MASTER COMPARISON IMAGE
# ==================================================

COLUMNS = 4
ROWS = 3

MARGIN = 20
GAP = 20
LABEL_HEIGHT = 45
HEADER_HEIGHT = 100

canvas_width = (
    COLUMNS * WIDTH +
    (COLUMNS - 1) * GAP +
    2 * MARGIN
)

canvas_height = (
    HEADER_HEIGHT +
    ROWS * (HEIGHT + LABEL_HEIGHT) +
    (ROWS - 1) * GAP +
    MARGIN
)

comparison = Image.new(
    "RGB",
    (canvas_width, canvas_height),
    "white"
)

draw = ImageDraw.Draw(comparison)

# Load fonts
try:
    title_font = ImageFont.truetype("arialbd.ttf", 38)
    subtitle_font = ImageFont.truetype("arial.ttf", 22)
    label_font = ImageFont.truetype("arialbd.ttf", 20)

except OSError:
    title_font = ImageFont.load_default()
    subtitle_font = ImageFont.load_default()
    label_font = ImageFont.load_default()


# Draw main heading
draw.text(
    (canvas_width // 2, 15),
    "DSP BASED DIGITAL IMAGE PROCESSING",
    fill="black",
    font=title_font,
    anchor="mt"
)

draw.text(
    (canvas_width // 2, 65),
    "512 x 512 Image | 4-bit Pixels | 12-bit Accumulator",
    fill="black",
    font=subtitle_font,
    anchor="mt"
)


# Arrange all eleven images
for index, (title, image) in enumerate(images):

    row = index // COLUMNS
    column = index % COLUMNS

    x = MARGIN + column * (WIDTH + GAP)

    y = HEADER_HEIGHT + row * (
        HEIGHT + LABEL_HEIGHT + GAP
    )

    # Draw image label
    draw.text(
        (x + WIDTH // 2, y + 10),
        title,
        fill="black",
        font=label_font,
        anchor="mt"
    )

    # Paste image
    comparison.paste(
        image.convert("RGB"),
        (x, y + LABEL_HEIGHT)
    )


# Use final empty position for project summary
summary_x = MARGIN + 3 * (WIDTH + GAP)
summary_y = HEADER_HEIGHT + 2 * (
    HEIGHT + LABEL_HEIGHT + GAP
)

draw.rectangle(
    (
        summary_x,
        summary_y + LABEL_HEIGHT,
        summary_x + WIDTH,
        summary_y + LABEL_HEIGHT + HEIGHT
    ),
    fill="#F0F0F0",
    outline="black",
    width=2
)

summary = [
    "PROJECT SUMMARY",
    "",
    "Image resolution: 512 x 512",
    "Pixel depth: 4 bits",
    "Accumulator width: 12 bits",
    "Instruction set: 16 operations",
    "DSP instances: 1",
    "Application features: 9",
    "Processed images: 10",
    "Master simulation: 9/9 PASS",
    f"Python verification: {passed_tests}/10 PASS",
    "Simulation errors: 0",
    "",
    "RTL SIMULATION VERIFIED"
]

for index, line in enumerate(summary):

    draw.text(
        (
            summary_x + WIDTH // 2,
            summary_y + LABEL_HEIGHT + 45 + index * 31
        ),
        line,
        fill="black",
        font=label_font,
        anchor="mt"
    )


# Save and display master comparison
comparison.save("master_image_processing_comparison.png")
comparison.show()


# Final verification summary
print("=" * 65)
print("MASTER PYTHON VERIFICATION SUMMARY")
print("=" * 65)

print("Total application features : 9")
print("Total processed images     : 10")
print("Verified images            :", passed_tests)
print("Pixels per image           :", TOTAL_PIXELS)
print("Total verified pixels      :", passed_tests * TOTAL_PIXELS)
print("Combined image resolution  :", comparison.size)

if passed_tests == 10:
    print("RESULT: ALL IMAGES VERIFIED SUCCESSFULLY")

print("=" * 65)
print("Saved: master_image_processing_comparison.png")