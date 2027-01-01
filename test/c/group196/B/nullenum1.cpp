#define NULL __null
enum E { A };
void o5(E e = NULL);
E g() { return NULL; }
int h(E e) { return e == NULL; }
E x2{NULL};
struct D { E d{NULL}; int n = NULL; };
