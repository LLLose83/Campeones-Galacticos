package players.effects
{
   import battle.Battle;
   
   public class Effect_Purify extends Effect
   {
      
      public function Effect_Purify(param1:Object, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function InitializeEffect() : void
      {
         super.InitializeEffect();
         _target = TARGET_ME;
         _inmediateConsumption = true;
         _affectsAt = Battle.STATE_UPDATE_EFFECTS_3;
         _isconsumedAt = Battle.STATE_UPDATE_EFFECTS_3;
         _hits = 1;
         _isAnnounceable = true;
      }
      
      override public function DoesEffect() : Boolean
      {
         if(_source == SOURCE_ITEM)
         {
            return _battle.GetPlayerAliens(_battle.activePlayerNumber)[_battle.itemTargetIndex].isAffectedByEnemyStateEffect();
         }
         if(_battle.GetPlayerAlien(_battle.activePlayerNumber).isAffectedByEnemyStateEffect())
         {
            _chance = int(_effectData.chance);
            return Math.random() <= _chance / 100;
         }
         return false;
      }
      
      override protected function Affect() : void
      {
         var _loc1_:Vector.<Effect> = null;
         var _loc2_:Effect = null;
         super.Affect();
         if(_source == SOURCE_ITEM)
         {
            _loc1_ = _battle.GetAlienEffectsByIndex(_battle.activePlayerNumber,_battle.itemTargetIndex);
         }
         else
         {
            _loc1_ = _battle.GetActiveAlienEffects();
         }
         for each(_loc2_ in _loc1_)
         {
            if(_loc2_.target == Effect.TARGET_ENEMY)
            {
               _loc2_.Wipe();
            }
         }
      }
   }
}

