const builtin = @import("builtin");

const std = @import("std");
const linux = std.os.linux;

const symbol = @import("../c.zig").symbol;
const errno = @import("../c.zig").errno;

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const expectEqualSlices = std.testing.expectEqualSlices;

comptime {
    if (builtin.target.isMuslLibC()) {
        symbol(&_exit, "_exit");

        symbol(&accessLinux, "access");
        symbol(&acctLinux, "acct");
        symbol(&chdirLinux, "chdir");
        symbol(&chownLinux, "chown");
        symbol(&close, "close");
        symbol(&posix_close, "posix_close");
        symbol(&fchownatLinux, "fchownat");
        symbol(&lchownLinux, "lchown");
        symbol(&chrootLinux, "chroot");
        symbol(&ctermidLinux, "ctermid");
        symbol(&dupLinux, "dup");

        symbol(&getegidLinux, "getegid");
        symbol(&geteuidLinux, "geteuid");
        symbol(&getgidLinux, "getgid");
        symbol(&getgroupsLinux, "getgroups");
        symbol(&getpgidLinux, "getpgid");
        symbol(&getpgrpLinux, "getpgrp");
        symbol(&setpgidLinux, "setpgid");
        symbol(&setpgrpLinux, "setpgrp");
        symbol(&getsidLinux, "getsid");
        symbol(&getpidLinux, "getpid");
        symbol(&getppidLinux, "getppid");
        symbol(&getuidLinux, "getuid");

        symbol(&rmdirLinux, "rmdir");
        symbol(&linkLinux, "link");
        symbol(&linkatLinux, "linkat");
        symbol(&pipeLinux, "pipe");
        symbol(&renameatLinux, "renameat");
        symbol(&symlinkLinux, "symlink");
        symbol(&symlinkatLinux, "symlinkat");
        symbol(&syncLinux, "sync");
        symbol(&unlinkLinux, "unlink");
        symbol(&unlinkatLinux, "unlinkat");

        symbol(&execveLinux, "execve");
    }
    if (builtin.target.isMuslLibC() or builtin.target.isWasiLibC()) {
        symbol(&swab, "swab");
        symbol(&confstr, "confstr");
    }
    if (builtin.target.isWasiLibC()) {
        symbol(&closeWasi, "close");
    }
}

fn _exit(exit_code: c_int) callconv(.c) noreturn {
    std.c._Exit(exit_code);
}

fn accessLinux(path: [*:0]const c_char, amode: c_int) callconv(.c) c_int {
    return errno(linux.access(@ptrCast(path), @bitCast(amode)));
}

fn acctLinux(path: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.acct(@ptrCast(path)));
}

fn chdirLinux(path: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.chdir(@ptrCast(path)));
}

fn chownLinux(path: [*:0]const c_char, uid: linux.uid_t, gid: linux.gid_t) callconv(.c) c_int {
    return errno(linux.chown(@ptrCast(path), uid, gid));
}

fn fchownatLinux(fd: c_int, path: [*:0]const c_char, uid: linux.uid_t, gid: linux.gid_t, flags: c_int) callconv(.c) c_int {
    return errno(linux.fchownat(fd, @ptrCast(path), uid, gid, @bitCast(flags)));
}

fn lchownLinux(path: [*:0]const c_char, uid: linux.uid_t, gid: linux.gid_t) callconv(.c) c_int {
    return errno(linux.lchown(@ptrCast(path), uid, gid));
}

fn chrootLinux(path: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.chroot(@ptrCast(path)));
}

fn ctermidLinux(maybe_path: ?[*]c_char) callconv(.c) [*:0]c_char {
    const default_tty = "/dev/tty";

    return if (maybe_path) |path| blk: {
        path[0..(default_tty.len + 1)].* = @bitCast(default_tty.*);
        break :blk path[0..default_tty.len :0].ptr;
    } else @ptrCast(@constCast(default_tty));
}

fn dupLinux(fd: c_int) callconv(.c) c_int {
    return errno(linux.dup(fd));
}

fn getegidLinux() callconv(.c) linux.gid_t {
    return linux.getegid();
}

fn geteuidLinux() callconv(.c) linux.uid_t {
    return linux.geteuid();
}

fn getgidLinux() callconv(.c) linux.gid_t {
    return linux.getgid();
}

fn getgroupsLinux(size: c_int, list: ?[*]linux.gid_t) callconv(.c) c_int {
    return errno(linux.getgroups(@intCast(size), list));
}

fn getpgidLinux(pid: linux.pid_t) callconv(.c) linux.pid_t {
    return errno(linux.getpgid(pid));
}

fn getpgrpLinux() callconv(.c) linux.pid_t {
    return @intCast(linux.getpgid(0)); // @intCast as it cannot fail
}

fn setpgidLinux(pid: linux.pid_t, pgid: linux.pid_t) callconv(.c) c_int {
    return errno(linux.setpgid(pid, pgid));
}

fn setpgrpLinux() callconv(.c) linux.pid_t {
    return @intCast(linux.setpgid(0, 0)); // @intCast as it cannot fail
}

fn getpidLinux() callconv(.c) linux.pid_t {
    return linux.getpid();
}

fn getppidLinux() callconv(.c) linux.pid_t {
    return linux.getppid();
}

fn getsidLinux(pid: linux.pid_t) callconv(.c) linux.pid_t {
    return errno(linux.getsid(pid));
}

fn getuidLinux() callconv(.c) linux.uid_t {
    return linux.getuid();
}

fn linkLinux(old: [*:0]const c_char, new: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.link(@ptrCast(old), @ptrCast(new)));
}

fn linkatLinux(old_fd: c_int, old: [*:0]const c_char, new_fd: c_int, new: [*:0]const c_char, flags: c_int) callconv(.c) c_int {
    return errno(linux.linkat(old_fd, @ptrCast(old), new_fd, @ptrCast(new), @bitCast(flags)));
}

fn pipeLinux(fd: *[2]c_int) callconv(.c) c_int {
    return errno(linux.pipe(@ptrCast(fd)));
}

fn renameatLinux(old_fd: c_int, old: [*:0]const c_char, new_fd: c_int, new: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.renameat(old_fd, @ptrCast(old), new_fd, @ptrCast(new)));
}

fn rmdirLinux(path: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.rmdir(@ptrCast(path)));
}

fn symlinkLinux(existing: [*:0]const c_char, new: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.symlink(@ptrCast(existing), @ptrCast(new)));
}

fn symlinkatLinux(existing: [*:0]const c_char, fd: c_int, new: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.symlinkat(@ptrCast(existing), fd, @ptrCast(new)));
}

fn syncLinux() callconv(.c) void {
    linux.sync();
}

fn unlinkLinux(path: [*:0]const c_char) callconv(.c) c_int {
    return errno(linux.unlink(@ptrCast(path)));
}

fn unlinkatLinux(fd: c_int, path: [*:0]const c_char, flags: c_int) callconv(.c) c_int {
    return errno(linux.unlinkat(fd, @ptrCast(path), @bitCast(flags)));
}

fn execveLinux(path: [*:0]const c_char, argv: [*:null]const ?[*:0]c_char, envp: [*:null]const ?[*:0]c_char) callconv(.c) c_int {
    return errno(linux.execve(@ptrCast(path), @ptrCast(argv), @ptrCast(envp)));
}

fn swab(noalias src_ptr: *const anyopaque, noalias dest_ptr: *anyopaque, n: isize) callconv(.c) void {
    var src: [*]const u8 = @ptrCast(src_ptr);
    var dest: [*]u8 = @ptrCast(dest_ptr);
    var i = n;

    while (i > 1) : (i -= 2) {
        dest[0] = src[1];
        dest[1] = src[0];
        dest += 2;
        src += 2;
    }
}

test swab {
    var a: [4]u8 = undefined;
    @memset(a[0..], '\x00');
    swab("abcd", &a, 4);
    try std.testing.expectEqualSlices(u8, "badc", &a);

    // Partial copy
    @memset(a[0..], '\x00');
    swab("abcd", &a, 2);
    try std.testing.expectEqualSlices(u8, "ba\x00\x00", &a);

    // n < 1
    @memset(a[0..], '\x00');
    swab("abcd", &a, 0);
    try std.testing.expectEqualSlices(u8, "\x00" ** 4, &a);
    swab("abcd", &a, -1);
    try std.testing.expectEqualSlices(u8, "\x00" ** 4, &a);

    // Odd n
    @memset(a[0..], '\x00');
    swab("abcd", &a, 1);
    try std.testing.expectEqualSlices(u8, "\x00" ** 4, &a);
    swab("abcd", &a, 3);
    try std.testing.expectEqualSlices(u8, "ba\x00\x00", &a);
}

fn close(fd: std.c.fd_t) callconv(.c) c_int {
    const signed: isize = @bitCast(linux.close(fd));
    if (signed < 0) {
        @branchHint(.unlikely);
        if (-signed == @intFromEnum(linux.E.INTR)) return 0;
        std.c._errno().* = @intCast(-signed);
        return -1;
    }
    return 0;
}

fn posix_close(fd: std.c.fd_t, _: c_int) callconv(.c) c_int {
    return close(fd);
}

fn closeWasi(fd: std.c.fd_t) callconv(.c) c_int {
    switch (std.os.wasi.fd_close(fd)) {
        .SUCCESS => return 0,
        else => |e| {
            std.c._errno().* = @intFromEnum(e);
            return -1;
        },
    }
}

const ConfStr = enum(c_int) {
    Path = 0,
    V6WidthRestrictedEnvs = 1,
    V7WidthRestrictedEnvs = 5,
    V6Ilp32Off32Cflags = 1116,
    V7ThreadsLdFlags = 1151,
};

fn confstr(name: c_int, buf: ?[*]c_char, len: usize) callconv(.c) usize {
    switch (name) {
        @intFromEnum(ConfStr.Path) => {
            const path: []const c_char = @ptrCast("/bin:/usr/bin");
            if (buf) |bufp| {
                const n = @min(len -| 1, path.len);
                @memcpy(bufp, path[0..n]);
                if (len > 0) bufp[n] = 0;
                if (len > path.len) return 0;
            }
            return path.len + 1;
        },
        @intFromEnum(ConfStr.V6WidthRestrictedEnvs)...@intFromEnum(ConfStr.V7WidthRestrictedEnvs),
        @intFromEnum(ConfStr.V6Ilp32Off32Cflags)...@intFromEnum(ConfStr.V7ThreadsLdFlags),
        => return 0,
        else => {
            std.c._errno().* = @intFromEnum(std.c.E.INVAL);
            return 0;
        },
    }
}

test confstr {
    // Some(?) of the CI tests don't link libc and libc is needed for setting errno.
    if (builtin.link_libc) {
        // Spec: https://pubs.opengroup.org/onlinepubs/9799919799/
        const path: [:0]const c_char = @ptrCast("/bin:/usr/bin");
        const path_len = path.len + 1;

        // "If len is 0 and buf is a null pointer, then confstr() shall still return
        // the integer value as defined below [...]"
        try expectEqual(path_len, confstr(@intFromEnum(ConfStr.Path), null, 0));
        try expectEqual(path_len, confstr(@intFromEnum(ConfStr.Path), null, path_len));

        // "If len is 0 and buf is not a null pointer, the result is unspecified."
        // Musl uses snprintf which returns the required len of the buffer, so this
        // implementation does the same.
        var buf: [path_len]c_char = undefined;
        try expectEqual(path_len, confstr(@intFromEnum(ConfStr.Path), &buf, 0));
        try expect(!std.mem.eql(c_char, path, &buf));

        // "If len is not 0, and if name has a configuration-defined value, confstr()
        // shall copy that value into the len-byte buffer pointed to by buf."
        try expectEqual(0, confstr(@intFromEnum(ConfStr.Path), &buf, path_len));
        try expectEqualSlices(c_char, path[0..path_len], &buf);

        // "If the string to be returned is longer than len bytes, including the
        // terminating null, then confstr() shall truncate the string to len-1 bytes
        // and null-terminate the result."
        const small_len = 5;
        var small_buf: [small_len]c_char = undefined;
        try expectEqual(path_len, confstr(@intFromEnum(ConfStr.Path), &small_buf, small_len));
        try expectEqualSlices(c_char, path[0 .. small_len - 1], small_buf[0 .. small_len - 1]);
        try expect(small_buf[small_len - 1] == 0);

        const large_len = 32;
        var large_buf: [large_len]c_char = undefined;
        try expectEqual(0, confstr(@intFromEnum(ConfStr.Path), &large_buf, large_len));
        try expectEqualSlices(c_char, path[0..path_len], large_buf[0..path_len]);
        try expect(large_buf[path_len - 1] == 0);

        // "If name does not have a configuration-defined value, confstr() shall
        // return 0 and leave errno unchanged."
        @memset(&buf, 0);
        for (@intFromEnum(ConfStr.V6WidthRestrictedEnvs)..@intFromEnum(ConfStr.V7WidthRestrictedEnvs) + 1) |name| {
            try expectEqual(0, confstr(@intCast(name), &buf, path_len));
            try expect(std.mem.allEqual(c_char, &buf, 0));
        }
        for (@intFromEnum(ConfStr.V6Ilp32Off32Cflags)..@intFromEnum(ConfStr.V7ThreadsLdFlags) + 1) |name| {
            try expectEqual(0, confstr(@intCast(name), &buf, path_len));
            try expect(std.mem.allEqual(c_char, &buf, 0));
        }

        // "If name is invalid, confstr() shall return 0 and set errno to indicate
        // the error."
        const invalid = @intFromEnum(ConfStr.V7ThreadsLdFlags) + 1;
        try expectEqual(0, confstr(@intCast(invalid), &buf, path_len));
        try expect(std.mem.allEqual(c_char, &buf, 0));
        try expectEqual(@intFromEnum(std.c.E.INVAL), std.c._errno().*);
    }
}
