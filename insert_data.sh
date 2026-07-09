#!/bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable to execute your script.

# Curățăm tabelele în siguranță indiferent de baza de date apelată
$PSQL "TRUNCATE teams, games RESTART IDENTITY CASCADE;"

# Citire directă linie cu linie (folosind redirecționarea standard de la final)
while IFS="," read -r YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Sărim peste rândul de header
  if [[ $YEAR != "year" ]]
  then
    # Eliminăm carriage return (\r) generat de formatul Windows CRLF pe containere cloud
    WINNER=$(echo "$WINNER" | tr -d '\r')
    OPPONENT=$(echo "$OPPONENT" | tr -d '\r')
    ROUND=$(echo "$ROUND" | tr -d '\r')
    OPPONENT_GOALS=$(echo "$OPPONENT_GOALS" | tr -d '\r')

    # ==========================================
    # 1. PROCESARE WINNER
    # ==========================================
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    if [[ -z $WINNER_ID ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$WINNER');"
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    fi

    # ==========================================
    # 2. PROCESARE OPPONENT
    # ==========================================
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    if [[ -z $OPPONENT_ID ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$OPPONENT');"
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    fi

    # ==========================================
    # 3. INSERARE MECI (GAMES)
    # ==========================================
    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS);"
  fi
done < games.csv

exit 0
