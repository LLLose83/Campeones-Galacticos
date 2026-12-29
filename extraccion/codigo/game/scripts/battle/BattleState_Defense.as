package battle
{
   import players.aliens.Alien;
   import players.skills.Skill;
   
   public class BattleState_Defense extends BattleState
   {
      
      private var _alien:Alien;
      
      private var _skill:Skill;
      
      private var _animationsActive:int;
      
      private var _state:int;
      
      private var _holdbackTime:int;
      
      public function BattleState_Defense(param1:Battle)
      {
         super(param1);
      }
      
      override public function Enter() : void
      {
         this._alien = _battle.GetPlayerAlien(_battle.activePlayerNumber);
         this._skill = _battle.skillUsed;
         this._state = 1;
      }
      
      override public function Update(param1:int) : void
      {
         super.Update(param1);
         if(this._state == 1)
         {
            this.PresentDefense();
         }
         else if(this._state == 2)
         {
            this._holdbackTime -= param1;
            if(this._holdbackTime <= 0)
            {
               this._state = -1;
               _battle.SetState(Battle.STATE_UPDATE_EFFECTS_3);
            }
         }
      }
      
      private function PresentDefense() : void
      {
         this._state = -1;
         _battle.battleHUD.skillDisplayer.ShowSkill(this._skill.type,_battle.activePlayerNumber,_battle.GetPlayerAlien(_battle.activePlayerNumber).id,this._skill.name,this.onPresentationComplete);
      }
      
      private function onPresentationComplete() : void
      {
         this.Defend();
      }
      
      private function Defend() : void
      {
         this._alien.SetState(Alien.ST_DEFENSE);
         _battle.SetNewEffectsToProcess(this._skill.GenerateEffects());
         this.UpdateMP();
      }
      
      private function UpdateMP() : void
      {
         if(this._skill.mp_cost > 0)
         {
            ++this._animationsActive;
            if(_battle.activePlayerNumber == 1)
            {
               _battle.battleHUD.AnimateMPBar(1,this.StatUpdateFinished);
            }
            else
            {
               _battle.battleHUD.AnimateMPBar(2,this.StatUpdateFinished);
            }
         }
         else
         {
            this.CheckDefenseEnd();
         }
      }
      
      private function StatUpdateFinished() : void
      {
         --this._animationsActive;
         this.CheckDefenseEnd();
      }
      
      private function CheckDefenseEnd() : void
      {
         if(this._animationsActive == 0)
         {
            this.HoldState();
         }
      }
      
      private function HoldState() : void
      {
         this._holdbackTime = 200;
         this._state = 2;
      }
      
      override public function Destroy() : void
      {
         _battle = null;
         this._alien = null;
         this._skill = null;
      }
   }
}

