// Copyright (c) 2026 the m3j authors.
// SPDX-License-Identifier: MIT

package m3j.rt;

/**
 * The value of T.m when the implementation of m that T has is found at run
 * time: its key names the class of T and the method.
 */
public interface MethodValue {
    /** The class of T and the method. */
    String key();

    /** Whether o is the value of the same T.m as v. */
    static boolean same(MethodValue v, Object o) {
        return o instanceof MethodValue w && v.key().equals(w.key());
    }
}
