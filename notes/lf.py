"""lf.py LEFTFILE K [W]: the K-th conflict left, each side as its differences from the base, by lines and in a long line by words"""
import sys,re,difflib
t=open(sys.argv[1],encoding='utf-8').read(); b=t.split('\n=== LEFT ')[int(sys.argv[2])]; W=int(sys.argv[3]) if len(sys.argv)>3 else 1500
h,r=b.split('\n--- ours\n',1); o,r=r.split('--- base\n',1); bs,r=r.split('--- theirs\n',1); th=re.split(r'\n(?=BY WORDS |\d+ merged)',r)[0].rstrip('\n')+'\n'
print('=====',h)
tk=lambda s:re.findall(r'\w+|\s+|[^\w\s]',s)
def d(a,b,n):
    print('--',n); A,B=a.split('\n'),b.split('\n')
    for op,i,j,k,l in difflib.SequenceMatcher(None,A,B,autojunk=False).get_opcodes():
        if op=='equal': continue
        x,y='\n'.join(A[i:j]),'\n'.join(B[k:l])
        if not x: print('+',y[:W]); continue
        if not y: print('-',x[:W]); continue
        X,Y=tk(x),tk(y); out=[]
        for q,a1,a2,b1,b2 in difflib.SequenceMatcher(None,X,Y,autojunk=False).get_opcodes():
            if q=='equal': s=''.join(X[a1:a2]); out.append(s if len(s)<90 else s[:40]+' … '+s[-40:])
            else: out.append('{-'+''.join(X[a1:a2])+'-}{+'+''.join(Y[b1:b2])+'+}')
        print('~',''.join(out)[:W*2])
d(bs,o,'ours'); d(bs,th,'theirs')
