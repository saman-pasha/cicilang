struct T { int *p; };
void owned(struct T *t) { own int *o = t->p++; }
int main(void) { return 0; }
