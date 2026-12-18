# Light 120 bpm bed with sound effects timed to film.html
import numpy as np, wave
R=44100;D=35;n=R*D;L=np.zeros(n+R*3);Q=np.zeros(n+R*3);rng=np.random.default_rng(4)
def add(t,x,p=0,v=1):
    i=int(t*R);x=x[:len(L)-i]*v;L[i:i+len(x)]+=x*(1-max(0,p));Q[i:i+len(x)]+=x*(1+min(0,p))
T=lambda d:np.arange(int(d*R))/R
f=lambda m:440*2**((m-69)/12)
def pluck(m,d=.7):t=T(d);return sum(np.sin(2*np.pi*f(m)*k*t)*np.exp(-t*(5+3*k))/k**1.4 for k in(1,2,3,4))
def bass(m,d=.42):t=T(d);return np.tanh(1.6*np.sin(2*np.pi*f(m)*t))*np.exp(-t*4)*np.minimum(1,t*200)
def pad(ms,d):t=T(d);e=np.minimum(1,t/.4)*np.minimum(1,(d-t)/.5);return sum(np.sin(2*np.pi*f(m)*t)+.5*np.sin(2*np.pi*f(m)*1.004*t) for m in ms)*e
def kick():t=T(.3);return np.sin(2*np.pi*(48*t+9*(1-np.exp(-t*30))))*np.exp(-t*11)
def noise(d,k):t=T(d);x=rng.normal(size=len(t));return np.diff(x,prepend=0)*np.exp(-t*k)
ch=[(57,60,64,67),(53,57,60,64),(60,64,67,71),(55,59,62,67)]
b=.5
for bar in range(17):
    c=ch[bar%4];t0=bar*2
    add(t0,pad(c,2.3),0,.028)
    if bar==16: add(t0,sum(pluck(m+12,2.5) for m in(60,64,67,72)),0,.12);add(t0,bass(36,1.2),0,.3);continue
    for j,k in enumerate([0,2,1,3,2,1,3,2]): add(t0+j*.25,pluck(c[k]+12),(-.4 if j%2 else .4),.11)
    if bar>=2:
        for j in range(4): add(t0+j*b,kick(),0,.42);add(t0+j*b+.25,noise(.06,70),.2,.045)
        for j in(1,3): add(t0+j*b,noise(.16,24),-.1,.085)
        for q in(0,.75,1.25): add(t0+q,bass(c[0]-24),0,.26)
def whoosh(d=.6):
    t=T(d);x=rng.normal(size=len(t));y=np.convolve(x,np.ones(24)/24,'same');return y*np.sin(np.pi*t/d)**2
def blip(m):t=T(.14);return np.sin(2*np.pi*f(m)*t)*np.exp(-t*32)
for t in(4,10.5,17,23.5,30): add(t-.05,whoosh(),0,.5)
for a,m in((.1,60),(.45,64),(.75,67),(1.3,76)): add(a,blip(m),0,.22)
for i in range(5): add(5.2+i*.25,blip(64+i*2),0,.22)
add(6.35,noise(.05,60),0,.25)
for a,m in((7.3,72),(8.1,76),(8.4,79),(9,84)): add(a,blip(m),0,.2)
for i in range(14): add(10.95+i*.09,noise(.02,160),.2,.1);
for i in range(9): add(14.35+i*.09,noise(.02,160),.2,.1)
for t0 in(12.4,15.3):
    for i in range(8): add(t0+i*.08,blip(79+[0,4,7,12,16,12,19,24][i]),(i%2-.5),.1)
for i in range(8): add(20.2+i*.2,blip(72+[0,2,4,7,9,12,14,16][i]),0,.14)
add(28.3,noise(.04,80),0,.22)
for i,m in enumerate((72,76,79,84)): add(28.5+i*.07,pluck(m),0,.16);add(30.15+i*.18,blip(67+i*3),0,.2)
add(31.2,pluck(84,1.2),0,.2)
x=np.stack([L,Q],1)[:n];d=np.zeros_like(x);k=int(.29*R);d[k:]=x[:-k,::-1]*.16;x=np.tanh((x+d)*1.25);x/=abs(x).max()/.85
x[-int(1.2*R):]*=np.linspace(1,0,int(1.2*R))[:,None]
w=wave.open('bed.wav','wb');w.setnchannels(2);w.setsampwidth(2);w.setframerate(R);w.writeframes((x*32767).astype('<i2').tobytes())
