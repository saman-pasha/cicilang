int h(int (*cb)(int) __attribute__((warn_unused_result)), int (*db)(int)) { cb(1); db(2); return cb(3); }
int k(float a, double *p __attribute__((warn_unused_result))); void m(void) { k(1, 0); }
