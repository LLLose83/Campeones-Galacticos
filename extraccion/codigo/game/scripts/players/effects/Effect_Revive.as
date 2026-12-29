package players.effects
{
   import battle.Battle;
   
   public class Effect_Revive extends Effect
   {
      
      public function Effect_Revive(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ME;
         _inmediateConsumption = true;
         _affectsAt = Battle.STATE_UPDATE_ITEM_EFFECTS;
         _isconsumedAt = Battle.STATE_UPDATE_ITEM_EFFECTS;
         _hits = 1;
      }
      
      override public function DoesEffect() : Boolean
      {
         return true;
      }
      
      override public function CalculateEffect() : void
      {
         _effectCalculatedPower = _alienTarget.hp * (_power / 100);
         if(_effectCalculatedPower <= 0)
         {
            _effectCalculatedPower = 1;
         }
      }
      
      override protected function Affect() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         super.Affect();
         _alienTarget.currentHp += _effectCalculatedPower;
         _loc1_ = _battle.GetAlienEffectsByIndex(_battle.activePlayerNumber,_battle.itemTargetIndex);
         _battle.battleHUD.UpdateSwapAliens(_alienTarget.playerNumber);
         for each(_loc2_ in _loc1_)
         {
            _loc2_.Wipe();
         }
      }
   }
}

