#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
#Clear tables to avoid duplicates on reruns
$PSQL "TRUNCATE TABLE games, teams RESTART IDENTITY"

    #Get team list
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
  do
  #Skip header row
    if [[ $YEAR != "year" ]]
    then
      #Check if WINNER is a team already present in the teams table
      WINNER_EXISTS=$($PSQL "SELECT name FROM teams WHERE name='$WINNER'")
        if [[ -z $WINNER_EXISTS ]]
        #Add team to teams table
        then
        $PSQL "INSERT INTO teams(name) VALUES('$WINNER')"
        WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
        fi
      #Check if OPPONENT is a team already present in the teams table
      OPPONENT_EXISTS=$($PSQL "SELECT name FROM teams WHERE name='$OPPONENT'")
        if [[ -z $OPPONENT_EXISTS ]]
        #Add team to teams table
        then
        $PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')"
        WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")
        fi

      #Get winner_id
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
      #Get opponent_id
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")

      #Add data to games table
      #YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
      $PSQL "INSERT INTO games(year,round,winner_id,opponent_id,winner_goals,opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)" 
    fi
  done