package battle
{
   import players.aliens.Alien;
   
   public class BattleState_Swap extends BattleState
   {
      
      private var _currentAlien:Alien;
      
      private var _nextAlien:Alien;
      
      private var _exiting:Boolean;
      
      private var _state:int;
      
      public function BattleState_Swap(param1:Battle)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         _battle.battleHUD.SetSwapsVisibility(1,true);
         _battle.battleHUD.SetSwapsVisibility(2,true);
         this._currentAlien = _battle.GetPlayerAlien(_battle.swapTargetPlayer);
         this._nextAlien = _battle.GetPlayerAlienByIndex(_battle.swapTargetPlayer,_battle.swapTargetAlien);
         this._state = 0;
      }
      
      override public function Update(param1:int) : void
      {
         if(this._state == 0)
         {
            if(this._currentAlien.currentHp > 0)
            {
               this._state = 1;
               this._currentAlien.SetState(Alien.ST_EXIT);
            }
            else
            {
               this._state = 2;
               this._nextAlien.SetState(Alien.ST_ENTER);
               _battle.SwapCompleted();
            }
         }
         else if(this._state == 1)
         {
            if(this._currentAlien.currentStateStr == Alien.ST_IDLE)
            {
               this._state = 2;
               this._nextAlien.SetState(Alien.ST_ENTER);
               _battle.SwapCompleted();
            }
         }
         else if(this._state == 2)
         {
            if(this._nextAlien.currentStateStr == Alien.ST_IDLE)
            {
               this.GoToNextState();
            }
         }
      }
      
      private function GoToNextState() : void
      {
         switch(_battle.previousState)
         {
            case Battle.STATE_DEFEATED_ALIEN:
               _battle.SetState(Battle.STATE_ACTION_MENU);
               break;
            case Battle.STATE_ACTION_MENU:
               _battle.SetState(Battle.STATE_UPDATE_EFFECTS_3);
               break;
            case Battle.STATE_ITEM:
               _battle.SetState(Battle.STATE_ACTION_MENU);
               break;
            case Battle.STATE_DEFEATED_ALIEN_2:
               _battle.SetState(Battle.STATE_END_TURN);
         }
      }
      
      override public function Destroy() : void
      {
         _battle = null;
         this._currentAlien = null;
         this._nextAlien = null;
      }
   }
}

