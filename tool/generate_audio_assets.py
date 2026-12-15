#!/usr/bin/env python3
"""Create original, redistributable KomBat audio assets using only Python stdlib.

The music is an original Afro-fusion-inspired fantasy score using synthesized
hand-drum, bell, plucked-string and bass timbres. It is not a field recording,
traditional performance, or imitation of sacred/ceremonial music.
"""
from pathlib import Path
import math, random, struct, wave

ROOT=Path(__file__).resolve().parents[1]
SFX=ROOT/"assets/audio/sfx"; MUSIC=ROOT/"assets/audio/music"
SFX.mkdir(parents=True,exist_ok=True); MUSIC.mkdir(parents=True,exist_ok=True)
SR=48000
random.seed(8217)

def write_wav(path, samples):
    peak=max((abs(x) for x in samples),default=1) or 1
    scale=min(0.92/peak,1.0)
    with wave.open(str(path),"wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h",int(max(-1,min(1,x*scale))*32767)) for x in samples))

def env(t,d,a=.008,r=.12):
    return min(1,t/max(a,.0001))*max(0,min(1,(d-t)/max(r,.0001)))

def noise_hit(d, low=80, high=2400, decay=8, tone=0):
    n=int(SR*d); out=[]; prev=0
    for i in range(n):
        t=i/SR; white=random.uniform(-1,1)
        # simple low-pass filtered noise plus tuned resonances
        prev=.72*prev+.28*white
        e=math.exp(-decay*t)
        v=prev*e + (math.sin(2*math.pi*low*t)*.55+math.sin(2*math.pi*high*t)*.18)*e
        if tone: v+=math.sin(2*math.pi*tone*t)*math.exp(-14*t)
        out.append(v)
    return out

def whoosh(d=.42, reverse=False):
    n=int(SR*d); out=[]
    for i in range(n):
        t=i/SR; p=t/d
        amp=(p if not reverse else 1-p)**1.5
        f=140+1500*(p if not reverse else 1-p)
        out.append((random.random()*2-1)*amp*.45*math.sin(math.pi*p)**.5 + math.sin(2*math.pi*f*t)*amp*.22)
    return out

def synth_fx():
    clips={
      "punch_light.wav":noise_hit(.24,110,1900,18,170),
      "punch_heavy.wav":noise_hit(.48,58,900,8,82),
      "kick_impact.wav":noise_hit(.38,48,650,10,62),
      "block_clang.wav":noise_hit(.31,420,2800,15,780),
      "parry_spark.wav":noise_hit(.52,1100,5200,7,1450),
      "weapon_clash.wav":noise_hit(.62,280,3600,5,510),
      "whoosh_fast.wav":whoosh(.32),
      "whoosh_heavy.wav":whoosh(.68),
      "launcher_burst.wav":noise_hit(.72,75,1700,4,110),
      "thunder_special.wav":noise_hit(1.35,34,1200,2.3,48),
      "finisher_sting.wav":noise_hit(1.7,90,2600,2,196),
      "victory_sting.wav":[], "defeat_sting.wav":[],
      "ui_confirm.wav":[], "ui_cancel.wav":[],
    }
    for name,buf in clips.items():
        if name=="victory_sting.wav" or name=="defeat_sting.wav":
            notes=[523,659,784,1047] if name.startswith("victory") else [392,330,262,196]
            for j,f in enumerate(notes):
                start=int(SR*j*.19); length=int(SR*.38)
                if len(buf)<start+length: buf.extend([0.0]*(start+length-len(buf)))
                for k in range(length):
                    t=k/SR; buf[start+k]+=math.sin(2*math.pi*f*t)*math.exp(-6*t)*.45
        elif name=="ui_confirm.wav" or name=="ui_cancel.wav":
            f=880 if name=="ui_confirm.wav" else 330
            buf=[math.sin(2*math.pi*f*i/SR)*math.exp(-18*i/SR)*.45 for i in range(int(SR*.18))]
        write_wav(SFX/name,buf)

def drum(t, freq, amp, decay=.7):
    e=math.exp(-decay*t)
    return amp*e*(math.sin(2*math.pi*freq*t)+.22*math.sin(2*math.pi*freq*2.01*t))

def pluck(t,freq,amp=.2,decay=3.5):
    e=math.exp(-decay*t)
    return amp*e*(math.sin(2*math.pi*freq*t)+.34*math.sin(2*math.pi*freq*2.01*t)+.12*math.sin(2*math.pi*freq*3.98*t))

def make_music(filename, bpm, seconds, menu=False):
    total=int(SR*seconds); out=[0.0]*total
    beat=60/bpm; bar=beat*4
    # D minor pentatonic / modal colour: D-F-G-A-C, original arrangement.
    scale=[73.42,87.31,98.0,110.0,130.81,146.83,174.61,196.0,220.0,261.63]
    for i in range(int(seconds/beat)+1):
        t0=i*beat
        if t0>=seconds: break
        # Alternating low talking-drum-like tones and dry shekere texture.
        d=drum(0, 66 if i%4 in (0,2) else 92, .42 if i%4==0 else .23, .9)
        start=int(t0*SR)
        for k in range(min(int(SR*.34),total-start)):
            t=k/SR
            v=drum(t,66 if i%4 in (0,2) else 92,.42 if i%4==0 else .23,.9)
            if i%2: v+=random.uniform(-.035,.035)*math.exp(-9*t)
            out[start+k]+=v
        # Bright plucked motif on offbeats, kora-like but synthesized.
        if i%2==1 or (menu and i%4==0):
            f=scale[(i*3+(i//4))%len(scale)]
            start=int((t0+beat*.5)*SR)
            for k in range(min(int(SR*.75),total-start)):
                out[start+k]+=pluck(k/SR,f,.16,4.2)
        # Low bass pulse on bar downbeat.
        if i%4==0:
            start=int(t0*SR)
            for k in range(min(int(SR*.5),total-start)):
                t=k/SR; out[start+k]+=.16*math.sin(2*math.pi*55*t)*math.exp(-3*t)
    # Soft sustained cinematic pad with slow amplitude movement.
    for i in range(total):
        t=i/SR
        pad=(math.sin(2*math.pi*73.42*t)+.45*math.sin(2*math.pi*110*t))*0.035
        out[i]+=pad*(.6+.4*math.sin(2*math.pi*t/8)**2)
    # Crossfade first/last 2 seconds for a clean loop.
    fade=int(SR*2)
    for i in range(fade):
        a=i/fade
        out[i]*=a
        out[-fade+i]*=(1-a)
    write_wav(MUSIC/filename,out)

def main():
    synth_fx()
    make_music("ancestral_fire_loop.wav",104,48,False)
    make_music("dawn_of_the_ancestors_menu.wav",88,36,True)
    print(f"Generated {len(list(SFX.glob('*.wav')))} SFX and {len(list(MUSIC.glob('*.wav')))} original music loops.")

if __name__=="__main__": main()
