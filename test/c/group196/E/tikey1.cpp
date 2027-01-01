#include "tikey.h"
int L::f() { return 2; }
int main() { L l; V v; K k; W w; int r = 0; for (int i = 0; i < 4; i++) try { th(i); } catch (L &) { r = r * 10 + 1; } catch (V &) { r = r * 10 + 2; } catch (K &) { r = r * 10 + 3; } catch (W &) { r = r * 10 + 4; }
  printf("%s %d %d %d %d\n", n1(), t1(&l), t1(&v), t1(&k), r); K *p = &v; printf("%d %d %d %d %d\n", typeid(*p) == ti(2), typeid(l) == ti(1), typeid(K) == ti(0), typeid(W) == ti(3), dynamic_cast<M2 *>(p)->g()); }
