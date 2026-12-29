package battle
{
   import players.aliens.Alien;
   import players.aliens.AlienInfo;
   import players.effects.Effect;
   
   public class BattleState_UpdateItemEffects extends BattleState
   {
      
      private const STATE_CHECK_NEW_EFFECTS:int = 0;
      
      private const STATE_APPLY_NEW_EFFECTS:int = 1;
      
      private const STATE_SHOWING_NEW_EFFECTS:int = 2;
      
      private const STATE_HOLDING:int = 3;
      
      private var _state:int;
      
      private var _alienOnScreen:Alien;
      
      private var _alienTarget:Alien;
      
      private var _alienTargetInfo:AlienInfo;
      
      private var _newEffects:Vector.<Effect>;
      
      private var _holdTime:int;
      
      private var _effectsToShow:Vector.<Effect>;
      
      private var _effectsThatAffected:Vector.<Effect>;
      
      private var _effectsGone:Vector.<Effect>;
      
      private var _animationsActive:int;
      
      public function BattleState_UpdateItemEffects(param1:Battle)
      {
         super(param1);
         this._alienTargetInfo = new AlienInfo();
      }
      
      override public function Enter() : void
      {
         this._alienOnScreen = _battle.GetPlayerAlien(_battle.activePlayerNumber);
         this._alienTarget = _battle.GetPlayerAlienByIndex(_battle.activePlayerNumber,_battle.itemTargetIndex);
         this._state = this.STATE_CHECK_NEW_EFFECTS;
         this.GetAlienCurrentStats();
      }
      
      private function GetAlienCurrentStats() : void
      {
         this._alienTargetInfo.alienID = this._alienTarget.id;
         this._alienTargetInfo.current_hp = this._alienTarget.currentHp;
         this._alienTargetInfo.current_mp = this._alienTarget.currentMp;
         this._alienTargetInfo.strength = this._alienTarget.totalStrength;
         this._alienTargetInfo.defense = this._alienTarget.totalDefense;
         this._alienTargetInfo.agility = this._alienTarget.totalAgility;
      }
      
      override public function Update(param1:int) : void
      {
         super.Update(param1);
         switch(this._state)
         {
            case this.STATE_CHECK_NEW_EFFECTS:
               this.CheckNewEffects();
               break;
            case this.STATE_HOLDING:
               this._holdTime -= param1;
               if(this._holdTime <= 0)
               {
                  this._state = -1;
                  this.GoToNextState();
               }
         }
      }
      
      private function CheckNewEffects() : void
      {
         var _loc1_:Effect = null;
         this._state = -1;
         this._newEffects = _battle.GetNewEffectsToProcess();
         if(this._newEffects != null)
         {
            for each(_loc1_ in this._newEffects)
            {
               _loc1_.SetUp(_battle,this._alienTarget,this._alienTarget);
               _loc1_.CalculateEffect();
            }
         }
         _battle.SetNewEffectsToProcess(null);
         this.ApplyAffects();
      }
      
      private function ApplyAffects() : void
      {
         var _loc1_:Effect = null;
         this._effectsThatAffected = new Vector.<Effect>();
         if(this._newEffects != null)
         {
            for each(_loc1_ in this._newEffects)
            {
               if(_loc1_.CheckAffect(Battle.STATE_UPDATE_ITEM_EFFECTS))
               {
                  this._effectsThatAffected.push(_loc1_);
               }
            }
         }
         this.CheckEffectsWiped();
         this.AddNewEffects();
         this.StartShowing();
      }
      
      private function StartShowing() : void
      {
         _battle.battleHUD.SetUpForItemEffects(this._alienTarget == this._alienOnScreen);
         this.ShowNewEffects();
      }
      
      private function CheckEffectsWiped() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         var _loc3_:* = 0;
         var _loc4_:int = 0;
         this._effectsGone = new Vector.<Effect>();
         _loc1_ = _battle.GetAlienEffectsByIndex(_battle.activePlayerNumber,_battle.itemTargetIndex);
         _loc3_ = _loc4_ = _loc1_.length - 1;
         while(_loc3_ >= 0)
         {
            _loc2_ = _loc1_[_loc3_];
            if(_loc2_.wiped)
            {
               _loc1_.splice(_loc3_,1);
               this._effectsGone.push(_loc2_);
            }
            _loc3_--;
         }
         _loc1_ = _battle.GetEnemyAlienEffects();
         _loc3_ = _loc4_ = _loc1_.length - 1;
         while(_loc3_ >= 0)
         {
            _loc2_ = _loc1_[_loc3_];
            if(_loc2_.wiped)
            {
               _loc1_.splice(_loc3_,1);
               this._effectsGone.push(_loc2_);
            }
            _loc3_--;
         }
      }
      
      private function AddNewEffects() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         if(this._newEffects.length > 0)
         {
            for each(_loc2_ in this._newEffects)
            {
               if(!_loc2_.inmediateConsumption)
               {
                  if(_loc2_.target == Effect.TARGET_ME)
                  {
                     _loc1_ = _battle.GetAlienEffectsByIndex(_battle.activePlayerNumber,_battle.itemTargetIndex);
                  }
                  else
                  {
                     _loc1_ = _battle.GetEnemyAlienEffects();
                  }
                  _loc1_.push(_loc2_);
               }
            }
         }
      }
      
      private function ShowNewEffects() : void
      {
         var _loc1_:Effect = null;
         this._state = this.STATE_SHOWING_NEW_EFFECTS;
         this._effectsToShow = new Vector.<Effect>();
         if(this._newEffects != null && this._newEffects.length > 0)
         {
            for each(_loc1_ in this._newEffects)
            {
               if(_loc1_.CheckShow())
               {
                  this._effectsToShow.push(_loc1_);
               }
            }
         }
         if(this._effectsToShow.length > 0)
         {
            if(this._alienTarget == this._alienOnScreen)
            {
               _battle.battleHUD.effectsDisplayer.ShowNewEffects(this._effectsToShow,this.ShowEffectsThatAffected);
            }
            else
            {
               _battle.battleHUD.showFxOnAlienOption(this.ShowEffectsThatAffected);
            }
         }
         else
         {
            this.ShowEffectsThatAffected();
         }
      }
      
      private function ShowEffectsThatAffected() : void
      {
         if(this._effectsThatAffected.length > 0)
         {
            if(this._alienTarget == this._alienOnScreen)
            {
               _battle.battleHUD.effectsDisplayer.ShowEffectsHit(this._effectsThatAffected,this.CheckPrimaryStatsChanges);
            }
            else
            {
               this.CheckPrimaryStatsChanges();
            }
         }
         else
         {
            this.CheckPrimaryStatsChanges();
         }
      }
      
      private function CheckPrimaryStatsChanges() : void
      {
         if(this._alienTarget == this._alienOnScreen)
         {
            this._animationsActive = 1;
            _battle.battleHUD.PrimaryStatsChangeByItem(this._alienTarget.playerNumber,this._alienTargetInfo,true,this.PrimaryStatsUpdateComplete);
         }
         else
         {
            this._animationsActive = 1;
            _battle.battleHUD.PrimaryStatsChangeByItem(this._alienTarget.playerNumber,this._alienTargetInfo,false,this.PrimaryStatsUpdateComplete);
         }
      }
      
      private function PrimaryStatsUpdateComplete() : void
      {
         --this._animationsActive;
         if(this._animationsActive <= 0)
         {
            this.ShowEffectsGone();
         }
      }
      
      private function ShowEffectsGone() : void
      {
         if(this._effectsGone.length > 0)
         {
            if(this._alienTarget == this._alienOnScreen)
            {
               _battle.battleHUD.effectsDisplayer.ShowEffectsGone(this._effectsGone,this.CheckSecondaryStatsChanges);
            }
            else
            {
               this.CheckSecondaryStatsChanges();
            }
         }
         else
         {
            this.CheckSecondaryStatsChanges();
         }
      }
      
      private function CheckSecondaryStatsChanges() : void
      {
         if(this._alienTarget == this._alienOnScreen)
         {
            this._animationsActive = 1;
            _battle.battleHUD.SecondaryStatsChangeByItem(this._alienTarget.playerNumber,this._alienTargetInfo,true,this.SecondaryStatsUpdateComplete);
         }
         else
         {
            this._animationsActive = 1;
            _battle.battleHUD.SecondaryStatsChangeByItem(this._alienTarget.playerNumber,this._alienTargetInfo,false,this.SecondaryStatsUpdateComplete);
         }
      }
      
      private function SecondaryStatsUpdateComplete(param1:Boolean = true) : void
      {
         --this._animationsActive;
         if(this._animationsActive <= 0)
         {
            this._state = this.STATE_HOLDING;
            this._holdTime = 1000;
         }
      }
      
      private function GoToNextState() : void
      {
         _battle.battleHUD.SetStatsVisibility(1,false);
         _battle.battleHUD.SetStatsVisibility(2,false);
         _battle.battleHUD.HideAliensMenu(this._alienTarget == this._alienOnScreen,this.ChangeState);
      }
      
      private function ChangeState() : void
      {
         _battle.SetState(Battle.STATE_ACTION_MENU);
      }
      
      override public function Destroy() : void
      {
         _battle = null;
         this._alienOnScreen = null;
         this._alienTarget = null;
         this._alienTargetInfo = null;
         this._newEffects = null;
         this._effectsToShow = null;
         this._effectsThatAffected = null;
         this._effectsGone = null;
      }
   }
}

