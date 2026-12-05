"""The fixture page with two elements pptkit.py cannot carry over."""
import pptkit_page


def landscape(theme):
    pptkit_page.RAW = True
    try:
        return pptkit_page.landscape(theme)
    finally:
        pptkit_page.RAW = False
