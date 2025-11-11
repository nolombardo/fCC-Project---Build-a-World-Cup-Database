#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

echo $($PSQL "TRUNCATE TABLE games, teams")

cat games.csv | while IFS=',' read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $YEAR != 'year' ]]
  then
    WINNER_ID="$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")"
    if [[ -z $WINNER_ID ]]
    then
      INSERT_WINNER="$($PSQL "INSERT INTO teams(name) VALUES ('$WINNER')")"
      if [[ $INSERT_WINNER == 'INSERT 0 1' ]]
      then
        WINNER_ID="$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")"
        echo "Inserted into teams table $WINNER with ID $WINNER_ID"
      fi
    fi
    OPPONENT_ID="$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")"
    if [[ -z $OPPONENT_ID ]]
    then
      INSERT_OPPONENT="$($PSQL "INSERT INTO teams(name) VALUES ('$OPPONENT')")"
      if [[ $INSERT_OPPONENT == 'INSERT 0 1' ]]
      then
        OPPONENT_ID="$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")"
        echo "Inserted into teams table $OPPONENT with ID $OPPONENT_ID"
      fi
    fi
    INSERT_GAME="$($PSQL "INSERT INTO games(year, winner_id, opponent_id, winner_goals, opponent_goals, round) VALUES ($YEAR, $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS, '$ROUND')")"
    if [[ $INSERT_GAME == 'INSERT 0 1' ]]
    then
      echo "Inserted a game into games table"
    fi
  fi
done