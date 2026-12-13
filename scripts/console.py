import os, serial, time
from pathlib import Path
port=os.environ['FIG_PORT']
class Console:
 def __init__(self,log,device=port):
  Path("logs").mkdir(exist_ok=True)
  self.log=Path(log).open('xb')
  self.s=serial.Serial(device,115200,timeout=.1,exclusive=True)
  self.s.reset_input_buffer()
 def wait(self,key,timeout=14):
  end=time.monotonic()+timeout
  data=b''
  while time.monotonic()<end:
   b=self.s.read(4096)
   if b:
    self.log.write(b);self.log.flush();data+=b
    if data.rstrip().endswith(key):
     print(repr(data[-220:]),flush=True)
     return data
  raise RuntimeError((key,repr(data[-220:])))
