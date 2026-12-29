package battle
{
   import players.Player;
   import players.aliens.AlienInfo;
   
   public class BattleGame
   {
      
      public static const GAME_TOURNAMENT:String = "Tournament";
      
      public static const GAME_QUICK_BATTLE:String = "QuickBattle";
      
      protected var _player:Player;
      
      protected var _gameType:String;
      
      public function BattleGame()
      {
         super();
      }
      
      public function setUp(param1:Player) : void
      {
         this._player = param1;
      }
      
      public function getAIAlienInfosForBattle() : Vector.<AlienInfo>
      {
         return null;
      }
      
      public function getAIInventoryData() : String
      {
         return "";
      }
      
      public function getAIAliensIdsForBattle() : String
      {
         return "";
      }
      
      public function getBattleBackgroundID() : String
      {
         return "";
      }
      
      public function getGameType() : String
      {
         return this._gameType;
      }
      
      public function getRewards() : Object
      {
         return null;
      }
      
      public function battleWon() : void
      {
      }
      
      public function battleLost() : void
      {
      }
      
      public function destroy() : void
      {
      }
      
      public function getAIWatchId() : String
      {
         return "";
      }
      
      public function playMusic() : void
      {
      }
   }
}

