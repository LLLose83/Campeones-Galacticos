package battle
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import players.aliens.Alien;
   
   public class BattleState_EndTurn extends BattleState
   {
      
      private var _state:int;
      
      private var _alien:Alien;
      
      private var _timeLeft:int;
      
      private var _alienMarker:MovieClip;
      
      private var _animationOver:Boolean;
      
      public function BattleState_EndTurn(param1:Battle)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         this._alien = _battle.GetPlayerAlien(_battle.activePlayerNumber);
         this._state = 0;
      }
      
      override public function Update(param1:int) : void
      {
         if(this._state == 0)
         {
            if(this._alien.currentHp <= 0)
            {
               this._state = 2;
               _battle.SetState(Battle.STATE_DEFEATED_ALIEN_2);
            }
            else
            {
               this._state = 1;
               this._timeLeft = 1000;
               this._alienMarker = _battle.battleHUD.GetAlienMarker(_battle.activePlayerNumber);
               this._alienMarker.gotoAndPlay("out");
               this._alienMarker.addEventListener("wristOutOver",this.onWristOutOver);
            }
         }
         else if(this._state == 1)
         {
            this._timeLeft -= param1;
            if(this._timeLeft <= 0)
            {
               this._state = 3;
               this.CheckNextState();
            }
         }
      }
      
      private function onWristOutOver(param1:Event) : void
      {
         this._animationOver = true;
         this._alienMarker.removeEventListener("wristOutOver",this.onWristOutOver);
         this.CheckNextState();
      }
      
      private function CheckNextState() : void
      {
         if(this._animationOver && this._timeLeft <= 0)
         {
            _battle.EndTurn();
         }
      }
      
      override public function Destroy() : void
      {
         _battle = null;
         this._alien = null;
      }
   }
}

