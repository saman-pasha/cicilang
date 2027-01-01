struct point { int x, y; };
int d1(struct point p, struct point *q) { return p->x + p->z + q.x + q.w; }
int d2(struct point p) { p->z = 3; p->x = 4; return p.x; }
int d3(struct point p) { return (&p)->z + p->w; }
