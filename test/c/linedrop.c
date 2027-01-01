/* read under -DWITH_LINE, then under none: the second read's error is at the file's own line (1.6.162) */
#ifdef WITH_LINE
#line 40 "orig.c"
#endif
int bad(void) { return 1 +; }
