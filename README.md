# JuAutoGUI

[![Build Status](https://github.com/ayashrath/JuAutoGUI.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/ayashrath/JuAutoGUI.jl/actions/workflows/CI.yml?query=branch%3Amain)

JuAutoGUI is a GUI automation package, created for Julia. It allows simulating human input interactions (keyboard and mouse) via code. 

## Current Plan

Start working on getting the basics for making this work clear. After that is somewhat done, shall write it up and then start coding properly. The first focus for getting stuff working after defining the main rule sets will be to get it working for Linux (in general) then maybe later on Windows.

## To-Do

Mouse, Keyboard Input Handling - libevdev (Display server agnostic)
Screen and Audio Capture - Pipewire (Display server agnostic)
Support for TTY (Linux) - reading text or pixel data based on the kind

## Challenges

Figuring out a way to get an absolute position of cursor with libevdev
Add sleep timers to allow userspace to get stuff done
Type cast everything that makes sense

## Progress

Doesn't exist

## Disclaimer

I am relatively new to Julia and this is my first package that I have ever tired to write (am using the following article as a guide currently - [article](https://julialang.org/contribute/developing_package/). It is inspired by [PyAutoGUI](https://github.com/asweigart/pyautogui), but doesn't try to create an one to one rewriting of the code.

I use a Linux system running X11, thus I plan to start with it. I can get access to a Windows PC easily, thus should not be a big problem - but as for making it work and testing it with MacOS, its a no go.

It is just a project I am doing on my spare time, thus don't expect it to start working from nowhere.

Also along with the problem, I need to figure out how to use test/ effectively as well as .github/ as I have no clue about them.

## Contributing

IDK, but I will need help later on (as I have not eat really grasped an idea yet). But if you have any suggestions, please get in touch with me directly, or just raise a issue on the repo.

## Dependencies 

Later on I shall make it such that it prompts that when working (probably), but for now. Also    

1. libevdev-devel