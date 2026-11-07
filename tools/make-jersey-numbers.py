import sys,pathlib
sys.path.insert(0,r"D:\football-club-2026\tools\video-analysis")
from PIL import Image, ImageFont, ImageDraw
root=pathlib.Path(r"D:\football-club-2026")
image=Image.new("RGBA",(640,96),(255,255,255,0))
font=ImageFont.truetype(str(root/"assets/fonts/BarlowCondensed-SemiBold.ttf"),88)
draw=ImageDraw.Draw(image)
for n in range(10):
 text=str(n);box=draw.textbbox((0,0),text,font=font)
 draw.text((n*64+(64-(box[2]-box[0]))/2-box[0],(96-(box[3]-box[1]))/2-box[1]),text,font=font,fill=(255,255,255,255))
image.save(root/"assets/players/jersey-numbers.png")
print("Created jersey number atlas from the project's OFL font")