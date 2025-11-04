<!DOCTYPE html>
<html lang="en">
<head>
   <meta charset="UTF-8">
   <title>SQL CHALLENGE</title>
   <link href="style.css" type="text/css" rel="stylesheet">
</head>
<body>
   <section>
      <h1 id="title">Guess the user!</h1>
      <p>You can check if a user exists in our database</p>
      <p>For security reasons though we wont actually let you know the result of the query</p>
      <p>It's a feature not a bug!</p>
      <form action="" method="POST" autocomplete="off">
         <label for="username">User</label>
         <input type="text" id="username" name="username" required><br><br>


         <label for="debug">Enable Debug Mode</label>
         <input type="radio" id="debug_yes" name="debug" value="yes">
         <label for="debug_yes">Yes</label>
         <input type="radio" id="debug_no" name="debug" value="no" checked>
         <label for="debug_no">No</label><br><br>
         <input type="submit" value="Submit">
      </form>
   </section>

   <section>
   <h2> Objective </h2>
   <p> 1. Find the username </p>
   <p> 2. Find the users password </p>
   <p> 3. Get a shell on target </p>
   <p> 4. Become Root </p> 
   <p> Good Luck!!! </p>
   <br>
   <br>
   <p>Notes:</p>
   <p>- Username and password only have lowercase letters</p>
   <p>- Hint for shell: SU5UTyBPVVRGSUxF </p> 
   </section>
   <?php
   if ($_SERVER["REQUEST_METHOD"] == "POST") {
      $username = $_POST['username'];
      $debug = isset($_POST['debug']) && $_POST['debug'] === 'yes';

      // Database connection details
      $servername = "localhost";
      $dbname = "appdb";
      $dbusername = "appuser";
      $dbpassword = "apppass";

      $conn = new mysqli($servername, $dbusername, $dbpassword, $dbname, 3306);

      if ($conn->connect_error){
         echo "<p>Error: Couldn't connect. </p>".$conn->connect_error;
      } else {
	 $query = "SELECT * FROM users WHERE username = '$username';";
	 
         if ($debug) {
            echo "<p>DEBUG:</p>";
	    echo "<p>'$query'</p>";
	 }

         $result = $conn->query($query);
         
	 //if ($result->num_rows > 0){
	 //   echo "<p>User exists</p>";
	 //} else {
	 //   echo "<p>User Does Not Exist</p>";
	 //}


      }
      $conn->close(); 
   }
   ?>

</body>
</html>
