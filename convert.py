from PIL import Image, ImageDraw

# Buka gambar Kaurokowaguri
img_path = r'c:\DevProjects\Azuz_Boot\Asst\1920 x 1200 Kaurokowaguri.jpeg'
img = Image.open(img_path).convert('RGBA')

# Resize ke 1920x1200
img_1200 = img.resize((1920, 1200), Image.Resampling.LANCZOS)
img_1200.save(r'c:\DevProjects\Azuz_Boot\backgrounds\1920x1200.png')

# Crop jadi 1920x1080 (potong atas dan bawah sedikit agar proporsional)
top = (1200 - 1080) // 2
img_1080 = img_1200.crop((0, top, 1920, top + 1080))
img_1080.save(r'c:\DevProjects\Azuz_Boot\backgrounds\1920x1080.png')

# Buat file particle.png untuk animasi Plymouth (bola cahaya soft blue)
size = 32
particle = Image.new('RGBA', (size, size), (0, 0, 0, 0))
draw = ImageDraw.Draw(particle)
center = size // 2

for radius in range(center, 0, -1):
    # Curve eksponensial agar glow terlihat halus
    alpha = int(255 * (1 - (radius / center)**1.2))
    # Soft Blue: #82AAFF -> RGB(130, 170, 255)
    draw.ellipse((center - radius, center - radius, center + radius - 1, center + radius - 1), fill=(130, 170, 255, alpha))

particle.save(r'c:\DevProjects\Azuz_Boot\plymouth\azuz-plymouth\particle.png')
print("✅ Konversi gambar sukses!")
