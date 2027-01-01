struct buf { own int *data; int n; };
typedef const struct buf cbuf; typedef cbuf *cbp;
void a(cbp b) { b->data = 0; }
void c(cbuf b) { b.data = 0; }
