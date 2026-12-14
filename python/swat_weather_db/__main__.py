import sys

from .gui import main

main(sys.argv[1] if len(sys.argv) > 1 else None)
