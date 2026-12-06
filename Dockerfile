# Use an official Debian image as a base
FROM debian:latest

# Install stow
RUN apt update && apt install -y stow

# Set the working directory
WORKDIR /app/stow

# Set the command to run stow
CMD ["stow"]
