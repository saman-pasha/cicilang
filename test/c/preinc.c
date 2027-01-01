int main(void) {
#if defined(FROM_INC1) && defined(FROM_INC2)
  return FROM_INC1 + FROM_INC2 + inc2_after_inc1;
#else
  return 0;
#endif
}
