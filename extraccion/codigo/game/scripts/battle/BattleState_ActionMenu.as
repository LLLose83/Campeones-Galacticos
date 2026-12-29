package battle
{
   import players.aliens.Alien;
   
   public class BattleState_ActionMenu extends BattleState
   {
      
      private var _alien:Alien;
      
      private var state:int;
      
      public function BattleState_ActionMenu(param1:Battle)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         this._alien = _battle.GetPlayerAlien(_battle.activePlayerNumber);
         this.state = 1;
         if(_battle.activePlayerNumber == 1)
         {
            _battle.battleHUD.SetBlock(false);
            _battle.battleHUD.SetP1StatsAlienStats(_battle.GetPlayerAlien(1));
            _battle.battleHUD.SetSwapButtonsActive(true);
            _battle.battleHUD.SetSwapsVisibility(1,true);
            _battle.battleHUD.SetSwapsVisibility(2,true);
            _battle.battleHUD.ShowActionsButtons();
            _battle.battleHUD.UpdateP1ActionsMenusActive();
         }
      }
      
      override public function Update(param1:int) : void
      {
         super.Update(param1);
         if(this.state == 1)
         {
            this.state = -1;
            if(_battle.activePlayerNumber == 2)
            {
               _battle.GetAIPlayer().ChooseAction();
            }
         }
      }
      
      override public function Leave() : void
      {
         _battle.battleHUD.SetBlock(true);
         _battle.battleHUD.SetSwapButtonsActive(false);
         _battle.battleHUD.SetSwapsVisibility(1,false);
         _battle.battleHUD.SetSwapsVisibility(2,false);
      }
      
      override public function Destroy() : void
      {
         this._alien = null;
         _battle = null;
      }
   }
}

