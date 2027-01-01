struct cn { int fd; }; typedef struct cn carr[3];
int f(struct cn p[2]) { struct cn c[10]; carr d; int m[2][2]; int k = c.fd; k = c.zz; k = m.x; k = d.fd; k = p.fd; return c->fd + c[0].zz; }
