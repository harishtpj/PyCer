# Commandline Interface for PyCer Compiler

import argparse
import os
import sys

from src.pipeline import post_process, translate2C


def gen_arg_parser() -> argparse.ArgumentParser:
    """
    Generate an argument parser for the 'pycer' command-line tool.

    Returns:
        An instance of the ArgumentParser class.
    """
    parser = argparse.ArgumentParser(
        prog='pycer',
        description='Python to C Compiler'
    )
    parser.add_argument(
        'File',
        metavar='file',
        type=str,
        help="The File to compile"
    )
    parser.add_argument(
        "-S",
        "--source",
        action="store_true",
        help="only Compiles Python to C source code"
    )
    parser.add_argument(
        "-v",
        "--version",
        action="version",
        version="v1.0.0",
        help="shows version info of PyCer"
    )
    parser.add_argument(
        "cflags",
        nargs=argparse.REMAINDER,
        help="Flags to the C compiler"
    )
    return parser


def main() -> None:
    args = gen_arg_parser().parse_args()
    cfname = args.File[:-3] + '.cpp'
    cflags = ' '.join(args.cflags)
    cfname = f"_{cfname}" if not args.source else cfname

    with open(args.File) as f:
        source_code = f.read()

    py2c_src = translate2C(source_code).replace("PTR", "*")

    with open(cfname, 'w') as f:
        f.write(post_process(py2c_src))

    if not args.source:
        if os.system(f"g++ {cfname} -o {args.File[:-3]} {cflags}") != 0:
            sys.exit(-1)


if __name__ == "__main__":
    main()
