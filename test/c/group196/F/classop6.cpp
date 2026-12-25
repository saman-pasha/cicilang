struct In { int a; }; struct Ct { Ct(); int a; void m(); };
struct S { struct In { int a; }; struct Jn { Jn(); int a; }; In in(); In ii; Jn jn(); Jn jj; };
In gin(); Ct ct();
void t(S q, In i, Ct c) {
    i + 1; c + 1; q.jj + 1; q.ii + 1;
    gin() + 1; ct() + 1;
    -i; -c; -q.jj; -q.ii;
    i == i;
    c == c;
    q.ii == q.ii;
    if (i) {} 
    if (c) {} 
    if (q.ii) {}
    if (q.jj) {}
}
void t2(S q, In i, Ct c) {
    i(); 
    c(1); 
    q.ii();
    q.jj();
    i[1]; c[1]; q.ii[1]; q.jj[1];
    !i; !q.jj;
    i++; q.ii++; ++c;
    i += 1; q.ii += 1; c += 1;
}
