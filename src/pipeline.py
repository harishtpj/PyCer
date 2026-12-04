"""Compilation pipeline: translate Python source to C++ source."""

import re
from io import StringIO

from src.bytecode_walker import translate
from src.translator_c import TranslatorC
from utils.chelpers import cpprelude


def translate2C(source_code: str) -> str:
    """
    Translates the given source code using a TranslatorC object.

    Args:
        source_code: The source code to be translated.

    Returns:
        The translated code as a string.
    """
    file_stdout = StringIO()
    translator = TranslatorC(save_to=file_stdout)
    translate(translator, source_code)
    return file_stdout.getvalue()


def post_process(py2c_src: str) -> str:
    """
    Remove the leading whitespace before the string "c" in the given Python to C source code.

    Args:
        py2c_src (str): The Python to C source code.

    Returns:
        str: The modified Python to C source code.
    """
    pattern = r"([ ]*)\"c\s*(.*?)\";"
    result = re.sub(pattern, r"\1\2;", py2c_src, count=0)

    pattern = r"/\*\s*c\s*(.*?)\s*\*/"
    result = re.sub(pattern, r"\1\n", result, flags=re.DOTALL, count=0)
    result = "extern \"C\" {\n" + result + "\n}\n"

    return cpprelude + result
