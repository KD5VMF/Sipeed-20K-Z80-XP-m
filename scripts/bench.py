from lab import *
def measure(name,command,p,required):
 send(command.encode()+b'\r',.005)
 c.s.timeout=65
 try:
  a=c.s.read_until(b'[',4096)
  while a.endswith(b'\x1b[') and len(a)<4096:
   chunk=c.s.read_until(b'[',4096)
   if not chunk:raise TimeoutError("start marker")
   a+=chunk
  start=time.monotonic()
  b=c.s.read_until(b']',8192)
  elapsed=time.monotonic()-start
 finally:c.s.timeout=.1
 c.log.write(a+b);c.log.flush()
 d=c.wait(p,40)
 print(name,round(elapsed,3),repr((a+b+d)[-165:]),flush=True)
 if not(a.endswith(b'[') and b.endswith(b']') and required in b+d):raise ValueError(name)
if __name__=='__main__':
 for name in sys.argv[1:]:
  if name not in ("RAMSCAN","BLIT","CRC16","DISKTEST","SPRINT"):raise ValueError(name)
  measure(name,name,b'B>',b'PASS')
