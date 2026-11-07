import math, random, struct, wave
from pathlib import Path
root=Path('D:/football-club-2026/assets/audio/effects')
sr=22050
rng=random.Random(2718)
for name, duration in [('kick',0.15),('whistle',0.8)]:
    samples=[]
    for i in range(int(sr*duration)):
        t=i/sr
        if name=='kick':
            value=(math.sin(2*math.pi*(105*t-160*t*t))*0.6+rng.uniform(-1,1)*math.exp(-t*100)*0.35)*math.exp(-t*27)
        else:
            env=min(1,t*80)*min(1,(duration-t)*30)
            gate=0.15 if 0.32<t<0.40 else 1
            value=(math.sin(2*math.pi*2850*t+0.5*math.sin(2*math.pi*17*t))*0.35+math.sin(2*math.pi*3720*t)*0.2)*env*gate
        samples.append(struct.pack('<h',int(max(-1,min(1,value))*24000)))
    with wave.open(str(root/(name+'.wav')),'wb') as out:
        out.setnchannels(1);out.setsampwidth(2);out.setframerate(sr);out.writeframes(b''.join(samples))
print('Authored kick/whistle effects generated.')
