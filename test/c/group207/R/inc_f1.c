struct S; struct S f(int); int g(struct S); void *p = (void *)f; void *(q[2]) = { (void *)g, 0 };
int main(void) { return p == q[0]; }
