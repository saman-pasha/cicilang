struct R { int id; R(int i) : id(i) {} ~R(); }; __attribute__((pure)) R pr(int); __attribute__((const)) R cr(int); __attribute__((pure)) int pi(int);
void f() { pr(1);
 cr(2);
 pi(3);
}
void g(int k) { pr(1), pi(2);
 k ? pr(4) : cr(5);
 (void)pr(6);
 pr(1), pr(2);
 for (pr(7); k; pr(8)) k--;
 for (; k; pr(8), k--) pr(9);
}
