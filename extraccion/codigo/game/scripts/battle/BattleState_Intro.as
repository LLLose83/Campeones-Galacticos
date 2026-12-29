package battle
{
   import players.aliens.Alien;
   
   public class BattleState_Intro extends BattleState
   {
      
      private var _alien1:Alien;
      
      private var _alien2:Alien;
      
      private var _enteringPlayers:Boolean;
      
      public function BattleState_Intro(param1:Battle)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         GameManager.Instance.battleGame.playMusic();
         this._alien1 = _battle.GetPlayerAlien(1);
         this._alien2 = _battle.GetPlayerAlien(2);
         this._enteringPlayers = true;
         _battle.battleHUD.BattleIntro();
         this._alien1.SetState(Alien.ST_ENTER);
         this._alien2.SetState(Alien.ST_ENTER);
      }
      
      override public function Update(param1:int) : void
      {
         if(this._enteringPlayers)
         {
            if(this._alien2.currentStateStr == Alien.ST_IDLE && this._alien1.currentStateStr == Alien.ST_IDLE)
            {
               this._enteringPlayers = false;
               _battle.SetState(Battle.STATE_BEGIN_TURN);
            }
         }
      }
      
      override public function Destroy() : void
      {
         _battle = null;
         this._alien1 = null;
         this._alien2 = null;
      }
   }
}

