struct S { int m = 4; };
int main() { S s; S *q = &s; return q->m(1); }
