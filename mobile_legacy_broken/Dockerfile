# Utilisation d'une image Ubuntu légère
FROM ubuntu:22.04

# Installation des dépendances système nécessaires
RUN apt-get update && apt-get install -y \
    curl git unzip xz-utils zip libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

# Création d'un utilisateur non-root (bonne pratique)
RUN useradd -m flutteruser
USER flutteruser
WORKDIR /home/flutteruser

# Installation du SDK Flutter (version stable)
RUN git clone https://github.com/flutter/flutter.git -b stable

# Ajout de Flutter au PATH
ENV PATH="/home/flutteruser/flutter/bin:/home/flutteruser/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Pré-téléchargement des dépendances et activation du Web
RUN flutter doctor
RUN flutter config --enable-web

# Copie des fichiers du projet
COPY --chown=flutteruser:flutteruser . .

# Récupération des packages Dart
RUN flutter pub get

# Exposition du port pour le serveur de développement
EXPOSE 8080


CMD ["flutter", "run", "-d", "web-server", "--web-port", "8080", "--web-hostname", "0.0.0.0"]