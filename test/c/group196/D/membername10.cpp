struct P { int a; }; typedef P *PP; typedef PP *PPP; PP fp();
int f(PP p, PPP q) { p.a = 1; q.a = 2; q->a = 3; fp().a = 4; auto r = p; r.a = 5; return p.a; }
