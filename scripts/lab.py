from console import Console
import sys,time,pathlib
P=pathlib.Path
c=Console('logs/lab'+str(time.time()))
def send(data,delay=.0015):
 for b in data:
  c.s.write(bytes([b]));time.sleep(delay)
def cmd(line,p=b'B>',t=50,req=None):
 send(line.encode()+b'\r',.005)
 return c.wait(p,t)
