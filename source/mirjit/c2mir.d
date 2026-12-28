/**
 * mirjit.c2mir — bindings to c2mir/c2mir.h (the C11 -> MIR frontend).
 *
 * Available only when MIR is built with c2mir (compile c2mir/c2mir.c into the
 * link). See the :c2mir dub configuration.
 */
module mirjit.c2mir;

public import mirjit.types;
import core.stdc.stdio : FILE;
import core.stdc.stdarg : va_list;

enum const(char)* COMMAND_LINE_SOURCE_NAME = "<command-line>";
enum const(char)* STDIN_SOURCE_NAME        = "<stdin>";

extern (C):

struct c2mir_macro_command
{
    int def_p;            /// #define (true) or #undef (false); not used by c2mir_compile
    const(char)* name;
    const(char)* def;    /// non-null selects #define, null selects #undef
}

/// Diagnostic kind passed to `c2mir_options.console_log`.
enum c2mir_log_type
{
    c2mir_log_verbose,
    c2mir_log_warning,
    c2mir_log_error,
    c2mir_log_syntax_error,
    c2mir_log_fatal_error,
}

/// Source position passed to `c2mir_options.console_log`.
struct c2mir_pos
{
    const(char)* fname;
    int lno, ln_pos;
}

/// Optional diagnostics callback. `message` is an unformatted printf-style
/// format consumed with `args`; `pos`, its strings and `message` are only
/// valid during the call.
alias c2mir_console_log_t = extern (C) void function(void* instance, c2mir_log_type type,
        const(c2mir_pos)* pos, const(char)* message, va_list args);

struct c2mir_options
{
    FILE* message_file;
    int debug_p, verbose_p, ignore_warnings_p, no_prepro_p, prepro_only_p;
    int syntax_only_p, pedantic_p, asm_p, object_p;
    size_t module_num;
    FILE* prepro_output_file; /// non-null for prepro_only_p
    const(char)* output_file_name;
    size_t macro_commands_num, include_dirs_num;
    c2mir_macro_command* macro_commands;
    const(char)** include_dirs;
    c2mir_console_log_t console_log; /// null if unused
    void* console_instance;          /// passed back as `instance`
}

/// Reader callback: returns the next char of source, or EOF.
alias c2mir_getc_func_t = extern (C) int function(void* data);

void c2mir_init(MIR_context_t ctx) nothrow @nogc;
void c2mir_finish(MIR_context_t ctx) nothrow @nogc;
int c2mir_compile(MIR_context_t ctx, c2mir_options* ops, c2mir_getc_func_t getc_func,
        void* getc_data, const(char)* source_name, FILE* output_file);

// ABI guards (x86_64/aarch64 LP64): must match sizeof(struct c2mir_options) in c2mir.h.
version (D_LP64)
{
    static assert(c2mir_options.sizeof == 120, "c2mir_options must be 120 bytes");
    static assert(c2mir_options.console_log.offsetof == 104);
    static assert(c2mir_pos.sizeof == 16, "c2mir_pos must be 16 bytes");
}
