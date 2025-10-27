from PIL import Image, ImageDraw, ImageFont
import os

# Criar uma imagem 512x512 com fundo azul
img = Image.new('RGB', (512, 512), color=(107, 154, 232))
draw = ImageDraw.Draw(img)

# Tentar usar uma fonte, se não conseguir, usar a fonte padrão
try:
    # Tentar usar Arial
    font = ImageFont.truetype('arial.ttf', 200)
except:
    try:
        # Tentar usar uma fonte padrão do sistema
        font = ImageFont.load_default()
    except:
        font = None

# Desenhar o texto "AP" (Alerta Ponto)
if font:
    draw.text((100, 150), 'AP', fill=(255, 255, 255), font=font)
else:
    # Se não conseguir carregar fonte, desenhar um círculo simples
    draw.ellipse([100, 100, 412, 412], fill=(255, 255, 255))

# Salvar a imagem
img.save('assets/icons/default_icon.png')
print("Ícone criado com sucesso!")
