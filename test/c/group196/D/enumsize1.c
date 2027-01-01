enum E; int f(void) { return sizeof(enum E); } int g(void) { enum E x; return 0; } enum E h(void); enum H; void m(enum H y) { }
