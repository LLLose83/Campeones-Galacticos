package
{
   public class ActionInputMapper
   {
      
      public static const UP:int = 0;
      
      public static const DOWN:int = 1;
      
      public static const LEFT:int = 2;
      
      public static const RIGHT:int = 3;
      
      public static const ACTION_1:int = 4;
      
      public static const ACTION_2:int = 5;
      
      public static const ACTION_3:int = 6;
      
      private static var _player1Keys:Vector.<int> = null;
      
      private static var _player2Keys:Vector.<int> = null;
      
      public function ActionInputMapper()
      {
         super();
      }
      
      public static function SetNumberOfPlayers(param1:int) : void
      {
         if(param1 == 1)
         {
            _player1Keys = new Vector.<int>();
            _player1Keys.push(Input.UP);
            _player1Keys.push(Input.DOWN);
            _player1Keys.push(Input.LEFT);
            _player1Keys.push(Input.RIGHT);
            _player1Keys.push(Input.Z);
            _player1Keys.push(Input.X);
            _player1Keys.push(Input.C);
         }
         else
         {
            _player1Keys = new Vector.<int>();
            _player1Keys.push(Input.S);
            _player1Keys.push(Input.X);
            _player1Keys.push(Input.Z);
            _player1Keys.push(Input.C);
            _player1Keys.push(Input.Q);
            _player1Keys.push(Input.W);
            _player1Keys.push(Input.E);
            _player2Keys = new Vector.<int>();
            _player2Keys.push(Input.UP);
            _player2Keys.push(Input.DOWN);
            _player2Keys.push(Input.LEFT);
            _player2Keys.push(Input.RIGHT);
            _player2Keys.push(Input.J);
            _player2Keys.push(Input.K);
            _player2Keys.push(Input.L);
         }
      }
      
      public static function keyDown(param1:int, param2:int) : Boolean
      {
         if(param2 == 1)
         {
            return Input.keyDown(_player1Keys[param1]);
         }
         if(_player2Keys)
         {
            return Input.keyDown(_player2Keys[param1]);
         }
         return false;
      }
      
      public static function keyHit(param1:int, param2:int) : Boolean
      {
         if(param2 == 1)
         {
            return Input.keyHit(_player1Keys[param1]);
         }
         if(_player2Keys)
         {
            return Input.keyHit(_player2Keys[param1]);
         }
         return false;
      }
      
      public static function keyForAction(param1:int, param2:int) : int
      {
         if(param2 == 1)
         {
            return _player1Keys[param1];
         }
         if(_player2Keys)
         {
            return _player2Keys[param1];
         }
         return Input.ESCAPE;
      }
   }
}

