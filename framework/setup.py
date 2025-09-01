#!/usr/bin/env python

# Copyright (C) 2015, Anveshak Inc.
# Created by C3ihub <www.c3ihub.com>.
# This program is free software; you can redistribute it and/or modify it under the terms of GPLv2

from anveshak import __version__

from setuptools import setup, find_namespace_packages

setup(name='anveshak',
      version=__version__,
      description='Anveshak control with Python',
      url='https://github.com/anveshak',
      author='Anveshak',
      author_email='hello@anveshak.com',
      license='GPLv2',
      packages=find_namespace_packages(exclude=["*.tests", "*.tests.*", "tests.*", "tests"]),
      package_data={'anveshak': ['core/anveshak.json',
                              'core/cluster/cluster.json', 'rbac/default/*.yaml']},
      include_package_data=True,
      install_requires=[],
      zip_safe=False,
      )
