import json,subprocess,sys
beats=json.load(open("beats.json"))
lines=[int(x) for x in sys.argv[1].split(",")]
ks=[f"{b['line']}.{b['k']}" for b in beats if b['line'] in lines]
out=subprocess.run(["python3","cyc.py",",".join(k+":abm" for k in ks)],capture_output=True,text=True).stdout.split("\n")
print(out[1].replace("local times = ","")); print(out[0])
