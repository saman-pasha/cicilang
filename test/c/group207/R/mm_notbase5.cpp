struct D { int k; }; struct B { int k; };
int f7(B *q) { return q->D::operator=(*q).k; }
