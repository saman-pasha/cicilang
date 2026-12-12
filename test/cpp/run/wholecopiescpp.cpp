// COPIES OF A NEW-EXPRESSION'S POINTER HOLD ITS VERY VALUE (1.6.128; the rule of whole copies, 1.6.126, in C++): a copy of the
// pointer and a cast of it delete the object, as the pointer itself does. Since 1.6.126 each was `a borrow consumed',
// the desugaring's block of the new-expression being no whole value
#include <cstdio>
struct Base { int b = 1; virtual ~Base() { std::printf("~Base\n"); } };
struct Other { int o = 2; virtual int v() { return o; } };
struct Derived : Other, Base { int d = 3; ~Derived() { std::printf("~Derived\n"); } };
int main() {
    int *p = new int(3);
    int *q = p;                       // a copy
    std::printf("%d\n", *q);
    delete q;
    int *a = new int[3]{1, 2, 3};
    int *b = a;
    std::printf("%d\n", b[2]);
    delete[] b;
    Base *bp = new Derived;           // a base at an offset
    delete (Derived *) bp;            // the cast names the whole object again
    Other *op = new Derived;
    Other *oq = op;
    std::printf("%d\n", oq->v());
    delete static_cast<Derived *>(oq);
    return 0;
}
