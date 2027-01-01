#pragma once
template <class T> struct Box {
  T v;
  int get() const { return missing; }
};
