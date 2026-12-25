struct S { int v; };
typedef struct S *lt1; typedef lt1 lt; typedef const lt clt;
namespace q { using lt1 = ::lt; inline int f(lt1 x) { return x->v; } }
namespace r { typedef clt lt1; inline int g(lt1 x) { return x->v; } namespace s { typedef lt1 *lt; int h(lt x) { return (*x)->v; } } }
int main() { S s{3}; r::lt1 p = &s; lt1 k = &s; k = nullptr; return q::f(&s) - 3 + r::g(&s) - 3 + r::s::h(&p) - 3 + (k != nullptr); }
